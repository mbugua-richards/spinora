# spinora

A social casino slot app built in Flutter with Supabase.

## Setup

1. Apply `supabase_schema.sql` in the Supabase SQL editor.
2. Install dependencies: `flutter pub get`
3. Run with credentials: `flutter run --dart-define=SUPABASE_URL=your_url --dart-define=SUPABASE_ANON_KEY=your_key`
4. For FVM pinning: `fvm use 3.x.x && fvm flutter run ...`

## Architecture

- **Server-authoritative RNG**: `spin_reels` Postgres function handles all balance updates and outcome generation.
- **RLS**: All writes to `wallets`, `wallet_ledger`, and `slot_spins` are restricted to service_role.
- **Domain services**: `AuthService`, `WalletService`, `SpinService`, `ConfigService` in `lib/src/services/`.
- **Compliance**: Age-gate screen (`/age-gate`) collects DOB and region before gameplay.

See `APP_REQUIREMENTS.md` for platform mechanics and `docs/IMPLEMENTATION_TRACKER.md` for checklist progress.
