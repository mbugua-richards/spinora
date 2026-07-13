# Fortune Trail — Asset Catalog & In-App Marketplace
### Companion to Platform Mechanics, Animation, and Narrative docs | Flutter + Supabase

---

## 1. Scope note

This system is an **in-app catalog of unique skins/assets** — each with an ID, rarity tier, and metadata — unlockable through play or purchase, displayed and equipped in-app. It is **not** a blockchain/NFT system and assets carry **no real-money resale value**. That distinction matters: a tradeable-for-cash skin economy tied to chance-based spin outcomes would compound the legal exposure already discussed in the Compliance sections of the MVP report (comparable to the CS:GO skin-gambling precedent). Keep this system strictly in-app-value-only.

---

## 2. Data model

```dart
class GameAsset {
  final String assetId;          // e.g. "reel_skin_coastal_003"
  final String category;         // reel_skin, symbol_set, chapter_theme, banner_frame, avatar_frame
  final String displayName;
  final Rarity rarity;           // common, rare, epic, legendary
  final String assetFileUri;     // path to the actual image/Lottie/Rive asset
  final String? unlockSource;    // "chapter_3_completion", "iap_bundle_x", "streak_day_7"
  final Map<String, dynamic> metadata; // chapter tie-in, palette, tags for filtering
}

enum Rarity { common, rare, epic, legendary }
```

Kept as **data (Supabase table), not hardcoded Dart** — this is what makes both "randomized" generation and future catalog additions cheap and auditable.

---

## 3. Supabase schema

```sql
create table assets (
  asset_id text primary key,
  category text not null,
  display_name text not null,
  rarity text not null check (rarity in ('common','rare','epic','legendary')),
  asset_file_uri text not null,
  unlock_source text,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz default now()
);

create table user_assets (
  user_id uuid references auth.users(id),
  asset_id text references assets(asset_id),
  acquired_at timestamptz default now(),
  primary key (user_id, asset_id)
);

alter table assets enable row level security;
alter table user_assets enable row level security;

create policy "anyone can read the catalog"
  on assets for select using (true);

create policy "users read own unlocks"
  on user_assets for select using (auth.uid() = user_id);

-- No insert/update policy for regular users on user_assets —
-- only security definer functions (grant_random_asset, grant_asset) can write.
```

`user_assets` is the per-player ownership ledger — same append-only, server-controlled pattern as the coin wallet, so ownership can't be client-spoofed.

---

## 4. Randomized / weighted unlock function

```sql
create or replace function grant_random_asset(p_user_id uuid, p_category text)
returns text
language plpgsql
security definer
as $$
declare
  v_asset_id text;
  v_roll float := random();
begin
  select asset_id into v_asset_id
  from assets
  where category = p_category
    and rarity = case
      when v_roll < 0.60 then 'common'
      when v_roll < 0.85 then 'rare'
      when v_roll < 0.97 then 'epic'
      else 'legendary'
    end
    and asset_id not in (select asset_id from user_assets where user_id = p_user_id)
  order by random()
  limit 1;

  if v_asset_id is not null then
    insert into user_assets (user_id, asset_id) values (p_user_id, v_asset_id)
    on conflict do nothing;
  end if;

  return v_asset_id;
end;
$$;
```

- Rarity weighting (60/25/12/3) is illustrative — tune per your economy design.
- Same `security definer` + server-side `random()` pattern as `spin_reels`, for the same reason: odds must be auditable and tamper-proof.
- **Pity mechanic** (optional): track a per-user rolling counter (e.g. in `user_assets` metadata or a small `pity_counters` table) to guarantee a rare+ after N commons — keep the threshold in the `config` table so it's tunable without a redeploy.

For **deterministic** unlocks (e.g. "complete chapter 3 → always get this specific banner frame"), use a simpler `grant_asset(p_user_id, p_asset_id)` function instead — reserve the random roll for reward-pool situations, not guaranteed story unlocks.

---

## 5. Generating the underlying asset content

| Approach | Best for |
|---|---|
| **Procedural palette variants** — one base illustration per category, tinted/bordered per rarity (bronze/silver/gold/prismatic) via script or `ColorFilter` | Cheapest way to get a large catalog from a small set of source art |
| **AI-generated base art**, hand-finished for keepers | Fast concepting for chapter-themed skins; I can help build the generation prompts/script if useful |
| **Commissioned/manual art** | Legendary-tier items specifically — these are what players screenshot and show off, so worth the extra polish cost |

---

## 6. In-app marketplace / catalog screen

- `GridView.builder` reading `assets` joined to `user_assets` for the current user (owned vs. locked state).
- Filter by `category` and `rarity`; locked items shown grayed out with their `unlock_source` displayed as flavor text (ties into the Atlas/Journal framing from the Narrative doc) — showing what exists before it's earned is a proven retention hook on its own.
- "Equip" action just updates a `equipped_assets` field (per category) on the user's profile — read by the slot screen and map screen to know which skin/theme to render.

```sql
create table equipped_assets (
  user_id uuid references auth.users(id) primary key,
  reel_skin text references assets(asset_id),
  chapter_theme_override text references assets(asset_id),
  avatar_frame text references assets(asset_id)
);
```

---

## 7. Guardrails to keep this system low-risk

- **No cash-out, no external trading, no marketplace between players.** If a peer-to-peer trading feature is ever considered later, treat it as a full legal re-review, not an incremental feature — it would reintroduce exactly the risk profile this design avoids.
- Keep purchase paths (if any assets are sold via IAP) clearly separated from chance-based unlocks in the UI, so players always know whether an item is guaranteed-for-purchase or a randomized reward — regulatory scrutiny on loot-box-style randomized purchases (distinct from gambling law) is a separate, growing area worth monitoring even without real-money resale.

---

## Suggested next step

I can write the actual Flutter grid-screen widget (catalog UI reading from this schema, filter/equip logic) so you have a working starting point to drop into the project.
