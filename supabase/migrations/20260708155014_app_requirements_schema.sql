create extension if not exists "pgcrypto";

create table if not exists profiles (
    id uuid primary key references auth.users (id) on delete cascade,
    username text,
    email text,
    coins int not null default 1000,
    vip boolean not null default false,
    created_at timestamptz not null default now()
);

alter table profiles add column if not exists username text;
alter table profiles add column if not exists email text;
alter table profiles add column if not exists coins int not null default 1000;
alter table profiles add column if not exists vip boolean not null default false;
alter table profiles add column if not exists date_of_birth date;
alter table profiles add column if not exists declared_region text;
alter table profiles add column if not exists created_at timestamptz not null default now();

create table if not exists wallets (
    id uuid primary key default gen_random_uuid(),
    profile_id uuid not null references profiles (id) on delete cascade,
    balance int not null default 1000,
    lifetime_earned int not null default 0,
    lifetime_spent int not null default 0,
    lifetime_purchased int not null default 0,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

alter table wallets add column if not exists profile_id uuid references profiles (id) on delete cascade;
alter table wallets add column if not exists balance int not null default 1000;
alter table wallets add column if not exists lifetime_earned int not null default 0;
alter table wallets add column if not exists lifetime_spent int not null default 0;
alter table wallets add column if not exists lifetime_purchased int not null default 0;
alter table wallets add column if not exists created_at timestamptz not null default now();
alter table wallets add column if not exists updated_at timestamptz not null default now();
create unique index if not exists wallets_profile_id_key on wallets (profile_id);

create table if not exists wallet_ledger (
    id uuid primary key default gen_random_uuid(),
    wallet_id uuid not null references wallets (id) on delete cascade,
    profile_id uuid not null references profiles (id) on delete cascade,
    delta int not null,
    type text not null,
    reason text not null,
    meta jsonb,
    created_at timestamptz not null default now()
);

create table if not exists slot_spins (
    id uuid primary key default gen_random_uuid(),
    user_id uuid references auth.users (id) on delete cascade,
    wallet_id uuid references wallets (id),
    bet int,
    payout int,
    result jsonb,
    created_at timestamptz not null default now()
);

alter table slot_spins add column if not exists user_id uuid references auth.users (id) on delete cascade;
alter table slot_spins add column if not exists wallet_id uuid references wallets (id);
alter table slot_spins add column if not exists bet int;
alter table slot_spins add column if not exists payout int;
alter table slot_spins add column if not exists result jsonb;
alter table slot_spins add column if not exists created_at timestamptz not null default now();

create table if not exists compliance_events (
    id uuid primary key default gen_random_uuid(),
    user_id uuid references auth.users (id) on delete cascade,
    event_type text not null,
    region text,
    ip_address text,
    meta jsonb,
    created_at timestamptz not null default now()
);

create table if not exists remote_config (
    id text primary key,
    value jsonb not null,
    description text,
    updated_at timestamptz not null default now()
);

insert into remote_config (id, value, description)
values
    ('region_blocklist', '["WA", "IL"]'::jsonb, 'Jurisdiction codes where gameplay/IAP must be blocked.'),
    ('rewarded_ad_daily_cap', '10'::jsonb, 'Maximum rewarded ads a player may watch per day.'),
    ('spend_limit_enabled', 'true'::jsonb, 'Master switch for spend-limit feature.'),
    ('disclosure_text_version', '"1.0.0"'::jsonb, 'Current approved disclosure text version.')
on conflict (id) do nothing;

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
    on conflict (id) do update
    set
        username = coalesce(profiles.username, excluded.username),
        email = coalesce(profiles.email, excluded.email);

    insert into wallets (profile_id, balance)
    values (v_user_id, 1000)
    on conflict (profile_id) do nothing;
end;
$$;

create or replace function spin_reels(p_bet int)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
    v_user_id uuid := auth.uid();
    v_wallet wallets%rowtype;
    v_payout int := 0;
    v_symbols text[] := array['CHERRY', 'BELL', 'SEVEN', 'LEMON', 'STAR'];
    v_reel1 text;
    v_reel2 text;
    v_reel3 text;
begin
    if v_user_id is null then
        raise exception 'Not authenticated';
    end if;

    if p_bet is null or p_bet <= 0 then
        raise exception 'Invalid bet';
    end if;

    perform ensure_player_account();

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

    v_reel1 := v_symbols[floor(random() * array_length(v_symbols, 1) + 1)];
    v_reel2 := v_symbols[floor(random() * array_length(v_symbols, 1) + 1)];
    v_reel3 := v_symbols[floor(random() * array_length(v_symbols, 1) + 1)];

    if v_reel1 = v_reel2 and v_reel2 = v_reel3 then
        case v_reel1
            when 'SEVEN' then v_payout := 500;
            when 'STAR' then v_payout := 250;
            when 'BELL' then v_payout := 180;
            when 'CHERRY' then v_payout := 150;
            when 'LEMON' then v_payout := 120;
            else v_payout := 0;
        end case;
    elsif v_reel1 = v_reel2 or v_reel2 = v_reel3 or v_reel1 = v_reel3 then
        v_payout := 50;
    end if;

    update wallets
    set
        balance = balance - p_bet + v_payout,
        lifetime_earned = lifetime_earned + v_payout,
        lifetime_spent = lifetime_spent + p_bet,
        updated_at = now()
    where id = v_wallet.id;

    update profiles
    set coins = v_wallet.balance - p_bet + v_payout
    where id = v_user_id;

    insert into slot_spins (user_id, wallet_id, bet, payout, result)
    values (
        v_user_id,
        v_wallet.id,
        p_bet,
        v_payout,
        jsonb_build_object('reels', array[v_reel1, v_reel2, v_reel3], 'payout', v_payout)
    );

    insert into wallet_ledger (wallet_id, profile_id, delta, type, reason, meta)
    values (
        v_wallet.id,
        v_user_id,
        v_payout - p_bet,
        'slots',
        'spin',
        jsonb_build_object(
            'balance_before', v_wallet.balance,
            'balance_after', v_wallet.balance - p_bet + v_payout,
            'bet', p_bet,
            'payout', v_payout,
            'reels', array[v_reel1, v_reel2, v_reel3]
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

alter table profiles enable row level security;
alter table wallets enable row level security;
alter table wallet_ledger enable row level security;
alter table slot_spins enable row level security;
alter table compliance_events enable row level security;
alter table remote_config enable row level security;

drop policy if exists "Users can read own profile" on profiles;
create policy "Users can read own profile"
    on profiles for select
    using (auth.uid() = id);

drop policy if exists "Users can update own profile" on profiles;
create policy "Users can update own profile"
    on profiles for update
    using (auth.uid() = id)
    with check (auth.uid() = id);

drop policy if exists "Users can read own wallet" on wallets;
create policy "Users can read own wallet"
    on wallets for select
    using (profile_id = auth.uid());

drop policy if exists "Users can read own wallet ledger" on wallet_ledger;
create policy "Users can read own wallet ledger"
    on wallet_ledger for select
    using (profile_id = auth.uid());

drop policy if exists "Users can read own spin history" on slot_spins;
create policy "Users can read own spin history"
    on slot_spins for select
    using (auth.uid() = user_id);

drop policy if exists "Users can read own compliance events" on compliance_events;
create policy "Users can read own compliance events"
    on compliance_events for select
    using (auth.uid() = user_id);

drop policy if exists "Users can insert own compliance events" on compliance_events;
create policy "Users can insert own compliance events"
    on compliance_events for insert
    with check (auth.uid() = user_id);

drop policy if exists "Anyone can read remote_config" on remote_config;
create policy "Anyone can read remote_config"
    on remote_config for select
    using (true);
