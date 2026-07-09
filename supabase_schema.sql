-- Supabase schema for Spinora Social Casino MVP
-- Run this in Supabase SQL editor or migration tool.

create extension if not exists "pgcrypto";

-- Player profile table used by the app for auth and identity.
create table
    if not exists profiles (
        id uuid primary key references auth.users (id) on delete cascade,
        username text not null unique,
        email text not null unique,
        coins int not null default 1000,
        vip boolean not null default false,
        date_of_birth date,
        declared_region text,
        created_at timestamptz not null default now ()
    );

-- Dedicated wallet table to support server-authoritative balance and lifetime metrics.
create table
    if not exists wallets (
        id uuid primary key default gen_random_uuid (),
        profile_id uuid not null references profiles (id) on delete cascade,
        balance int not null default 1000,
        lifetime_earned int not null default 0,
        lifetime_spent int not null default 0,
        lifetime_purchased int not null default 0,
        created_at timestamptz not null default now (),
        updated_at timestamptz not null default now ()
    );

create unique index if not exists wallets_profile_id_key on wallets (profile_id);

-- Ledger table for every wallet transaction and adjustment.
create table
    if not exists wallet_ledger (
        id uuid primary key default gen_random_uuid (),
        wallet_id uuid not null references wallets (id) on delete cascade,
        profile_id uuid not null references profiles (id) on delete cascade,
        delta int not null,
        type text not null,
        reason text not null,
        meta jsonb,
        created_at timestamptz not null default now ()
    );

-- Store each slot spin to support analytics, history, and rewards.
create table
    if not exists slot_spins (
        id uuid primary key default gen_random_uuid (),
        user_id uuid not null references auth.users (id) on delete cascade,
        wallet_id uuid references wallets (id),
        bet int not null,
        payout int not null,
        result jsonb not null,
        created_at timestamptz not null default now ()
    );

-- Audit log for compliance-gating events (age gate, region checks, self-exclusion).
create table
    if not exists compliance_events (
        id uuid primary key default gen_random_uuid (),
        user_id uuid references auth.users (id) on delete cascade,
        event_type text not null,
        region text,
        ip_address text,
        meta jsonb,
        created_at timestamptz not null default now ()
    );

-- Remote config table for runtime feature toggles and server-side settings.
create table
    if not exists remote_config (
        id text primary key,
        value jsonb not null,
        description text,
        updated_at timestamptz not null default now ()
    );

-- Optional table for legacy or example todo data.
create table
    if not exists todos (
        id serial primary key,
        name text not null,
        created_at timestamptz not null default now ()
    );

-- Seed remote config values used by the app.
insert into remote_config (id, value, description)
values
    (
        'region_blocklist',
        '["WA", "IL"]'::jsonb,
        'Jurisdiction codes where gameplay/IAP must be blocked.'
    ),
    (
        'rewarded_ad_daily_cap',
        '10'::jsonb,
        'Maximum rewarded ads a player may watch per day.'
    ),
    (
        'spend_limit_enabled',
        'true'::jsonb,
        'Master switch for spend-limit feature.'
    ),
    (
        'disclosure_text_version',
        '"1.0.0"'::jsonb,
        'Current approved disclosure text version.'
    )
on conflict (id) do nothing;

-- Creates the authenticated player's profile and wallet without granting
-- clients direct table insert permissions through RLS.
create or replace function ensure_player_account()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
    v_user_id uuid := auth.uid();
    v_email text;
    v_username text;
begin
    if v_user_id is null then
        raise exception 'Not authenticated';
    end if;

    select email into v_email from auth.users where id = v_user_id;
    v_email := coalesce(v_email, 'player-' || left(v_user_id::text, 8) || '@spinora.local');
    v_username := split_part(v_email, '@', 1);

    insert into profiles (id, username, email, coins)
    values (v_user_id, v_username, v_email, 1000)
    on conflict (id) do nothing;

    insert into wallets (profile_id, balance)
    values (v_user_id, 1000)
    on conflict (profile_id) do nothing;
end;
$$;

-- Server-authoritative spin function.
-- Uses client-supplied bet amount, locks the wallet row for update,
-- generates an auditable server-side outcome, and returns the result.
create or replace function spin_reels(p_bet int)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
    v_user_id uuid := auth.uid();
    v_wallet wallets%rowtype;
    v_payout int;
    v_result jsonb := '{"reels": [], "payout": 0}'::jsonb;
    v_symbols text[] := array['🍒', '🔔', '7️⃣', '🍋', '⭐'];
    v_reel1 text;
    v_reel2 text;
    v_reel3 text;
begin
    if v_user_id is null then
        raise exception 'Not authenticated';
    end if;

    select *
    into v_wallet
    from wallets
    where profile_id = v_user_id
    for update;

    if not found then
        raise exception 'Wallet not found';
    end if;

    if v_wallet.balance < p_bet then
        raise exception 'Insufficient balance';
    end if;

    select v_symbols[floor(random() * array_length(v_symbols, 1) + 1)]
    into v_reel1;
    select v_symbols[floor(random() * array_length(v_symbols, 1) + 1)]
    into v_reel2;
    select v_symbols[floor(random() * array_length(v_symbols, 1) + 1)]
    into v_reel3;

    v_result := json_build_object(
        'reels', array[v_reel1, v_reel2, v_reel3],
        'payout', 0
    );

    if v_reel1 = v_reel2 and v_reel2 = v_reel3 then
        case v_reel1
            when '7️⃣' then v_payout := 500;
            when '⭐' then v_payout := 250;
            when '🔔' then v_payout := 180;
            when '🍒' then v_payout := 150;
            when '🍋' then v_payout := 120;
            else v_payout := 0;
        end case;
    elsif v_reel1 = v_reel2 or v_reel2 = v_reel3 or v_reel1 = v_reel3 then
        v_payout := 50;
    else
        v_payout := 0;
    end if;

    v_result := json_build_object('reels', array[v_reel1, v_reel2, v_reel3], 'payout', v_payout);

    update wallets
    set
        balance = balance - p_bet + v_payout,
        lifetime_earned = lifetime_earned + v_payout,
        lifetime_spent = lifetime_spent + p_bet,
        updated_at = now()
    where id = v_wallet.id;

    insert into slot_spins (user_id, wallet_id, bet, payout, result)
    values (v_user_id, v_wallet.id, p_bet, v_payout, v_result);

    insert into wallet_ledger (wallet_id, profile_id, delta, type, reason, meta)
    values (
        v_wallet.id,
        v_user_id,
        v_payout - p_bet,
        'slots',
        'spin',
        json_build_object(
            'balance_before',
            v_wallet.balance,
            'balance_after',
            v_wallet.balance - p_bet + v_payout,
            'bet',
            p_bet,
            'payout',
            v_payout,
            'reels',
            array[v_reel1, v_reel2, v_reel3]
        )
    );

    return json_build_object(
        'reels', array[v_reel1, v_reel2, v_reel3],
        'payout', v_payout,
        'balance_before', v_wallet.balance,
        'balance_after', v_wallet.balance - p_bet + v_payout
    );
end;
$$;

-- RLS policies

alter table profiles enable row level security;
alter table wallets enable row level security;
alter table wallet_ledger enable row level security;
alter table slot_spins enable row level security;
alter table compliance_events enable row level security;
alter table remote_config enable row level security;

create policy "Users can read own profile"
    on profiles for select
    using (auth.uid() = id);

create policy "Users can update own profile"
    on profiles for update
    using (auth.uid() = id)
    with check (auth.uid() = id);

create policy "Users can read own wallet"
    on wallets for select
    using (exists (
        select 1 from profiles where profiles.id = wallets.profile_id and profiles.id = auth.uid()
    ));

create policy "Users can read own wallet ledger"
    on wallet_ledger for select
    using (exists (
        select 1 from profiles where profiles.id = wallet_ledger.profile_id and profiles.id = auth.uid()
    ));

create policy "Users can read own spin history"
    on slot_spins for select
    using (auth.uid() = user_id);

create policy "Users can read own compliance events"
    on compliance_events for select
    using (auth.uid() = user_id);

create policy "Users can insert own compliance events"
    on compliance_events for insert
    with check (auth.uid() = user_id);

create policy "Service role can write wallets"
    on wallets for all
    using (auth.jwt() ->> 'role' = 'service_role');

create policy "Service role can write wallet ledger"
    on wallet_ledger for all
    using (auth.jwt() ->> 'role' = 'service_role');

create policy "Service role can write slot spins"
    on slot_spins for all
    using (auth.jwt() ->> 'role' = 'service_role');

-- Allow anon to read remote_config (read-only for clients)
create policy "Anyone can read remote_config"
    on remote_config for select
    using (true);
