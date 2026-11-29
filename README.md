# Spinora

A social casino slot game built with Flutter and Supabase. Players spin with virtual coins only — there is no real-money gambling — and every spin is resolved on the server, not in the app.

> Status: MVP in active development. Core spin loop, wallet and auth work end to end; the marketplace and in-app purchases are not built yet.

## What it does

- **Age gate and sign-in** — an 18+ age gate, then Supabase email authentication.
- **Lobby and slots** — a three-reel slot machine with animated reels and a spin button.
- **Fortune Trail story map** — a chapter-based progression map that sits on top of the slots.
- **Wallet** — coin balance streamed live from the database, with a full ledger of every credit and debit.
- **Leaderboard and profile** screens.

## Engineering decisions

**The server decides every spin.** The client never generates a result or edits a balance. It calls one Postgres function, `spin_reels(p_bet)`, which runs as `security definer` and in a single transaction:

1. checks the caller is authenticated and the bet is positive,
2. locks the player's wallet row (`SELECT … FOR UPDATE`) so two fast taps can't spend the same coins twice,
3. rejects the spin if the balance is too low,
4. draws the three reels and works out the payout,
5. updates the wallet, writes the spin to `slot_spins`, and appends a `wallet_ledger` entry with the balance before and after.

The result is that a modified client can't cheat, and every coin movement can be audited.

**Row-level security on every table.** `profiles`, `wallets`, `wallet_ledger`, `slot_spins`, `compliance_events` and `remote_config` all have RLS enabled. Players can only read their own rows (`auth.uid()` policies), and there is no client write policy on wallets, the ledger or spins at all — balances can only change through `spin_reels`. That is why the publishable key can safely ship inside the app.

**Remote config.** Game settings live in a `remote_config` table, so they can change without shipping a new build.

**Compliance trail.** Age-gate and other compliance events are recorded in `compliance_events`.

## Tech stack

| Layer | Tools |
|---|---|
| App | Flutter (Dart 3), Material, Google Fonts, `shared_preferences` |
| Backend | Supabase — Postgres, Auth, Realtime, PL/pgSQL functions |
| Testing | `flutter_test` widget test, `flutter_driver` integration harness |
| Targets | Android, iOS, web, Windows, macOS, Linux |

## Project structure

```
lib/
  main.dart               app entry, routes, Supabase init
  screens/                slot machine and story map
  src/screens/            age gate, auth, lobby, home, leaderboard, profile, marketplace
  src/services/           auth, spin, wallet, config, Supabase data access
  widgets/                reels, spin button, chapter map painter
  theme/                  Fortune Trail theme
supabase/migrations/      schema, RLS policies, spin_reels and ensure_player_account
test/  test_driver/       widget and integration tests
```

## Running it locally

1. Create a Supabase project and apply `supabase/migrations/20260708155014_app_requirements_schema.sql` (or `supabase_schema.sql`) in the SQL editor.
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run with your own project's URL and publishable key:
   ```bash
   flutter run --dart-define=SUPABASE_URL=<your-project-url> --dart-define=SUPABASE_ANON_KEY=<your-publishable-key>
   ```
4. Run the tests:
   ```bash
   flutter test
   ```

## Roadmap

- Marketplace for coin packs (in-app purchase package is already a dependency)
- Daily-bonus notifications
- Bet-scaled payouts and more reel themes

---

Built by [Richard Mbugua](https://richardmbugua.work).
