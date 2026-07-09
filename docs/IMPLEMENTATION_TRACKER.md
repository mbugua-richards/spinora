# Spinora Implementation Tracker

Last updated: 2026-07-08

## Verified Working In Code

- [x] Supabase client initializes from `--dart-define` values, not hardcoded credentials.
- [x] `supabase_flutter` and `in_app_purchase` are installed in `pubspec.yaml`.
- [x] Flutter dependency resolution succeeds with `flutter pub get`.
- [x] Flutter analyzer passes with no issues.
- [x] Auth flow routes unauthenticated users to sign in/sign up first.
- [x] Account bootstrap uses `ensure_player_account()` RPC instead of direct client wallet inserts.
- [x] Age gate collects date of birth, declared region, and disclosure acceptance after auth.
- [x] Age gate writes DOB/region to `profiles` and logs compliance events.
- [x] Disclosure text is shown in-app before gameplay.
- [x] Slot spin UI calls `SpinService.spinReels()` instead of doing local RNG.
- [x] `spin_reels` RPC performs server-side RNG, wallet row locking, balance updates, spin logging, and ledger writes.
- [x] Wallet balance reads from Supabase and has a realtime stream helper.
- [x] Basic leaderboard reads wallet balances from Supabase.
- [x] RLS is enabled for app tables in the migration.
- [x] Remote config table is present and seeded with compliance/monetization flags.
- [x] No wallet balance is stored in browser local storage.

## Database

- [x] Migration created: `supabase/migrations/20260708155014_app_requirements_schema.sql`
- [x] Migration pushed to linked Supabase project `spinora` (`ydfbemsiijilbqyguopn`) on 2026-07-08.
- [x] Tables covered: `profiles`, `wallets`, `wallet_ledger`, `slot_spins`, `compliance_events`, `remote_config`.
- [x] Functions covered: `ensure_player_account()`, `spin_reels(p_bet int)`.
- [x] Policies covered: own-profile read/update, own-wallet read, own-ledger read, own-spin-history read, own-compliance read/insert, public remote-config read.

## Still Missing Or External

- [ ] IP-based geolocation lookup against `region_blocklist` from a backend Edge Function or middleware.
- [ ] Weekly/cohort leaderboard reset and server-side aggregation.
- [ ] Daily streak/login bonus server logic.
- [ ] Milestones/achievements and cosmetic unlock system.
- [ ] Apple receipt verification Edge Function.
- [ ] Google Play purchase verification and acknowledgement Edge Function.
- [ ] Stripe Checkout session endpoint and webhook verification for web.
- [ ] Rewarded ads integration with server-side daily cap enforcement.
- [ ] Voluntary spend limits and self-exclusion/cool-down enforcement.
- [ ] Play Integrity API / jailbreak detection integrations.
- [ ] Store-console work: iOS 17+ rating, simulated gambling disclosures, Android content rating, store metadata.
- [ ] QA work: device matrix, sandbox purchases, webhook failure paths, load testing, accessibility pass.

## Verification Notes

- `flutter pub get` passes.
- `flutter analyze` passes.
- `flutter test` could not run because the project does not currently have a `test/` directory.
