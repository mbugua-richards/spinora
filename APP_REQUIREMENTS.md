# Social Casino Slot App — Platform Mechanics & Logic

### Reference companion to the MVP Proposal Report | Flutter (iOS / Android / Web)

---

## 1. Shared Core Logic (all platforms)

The spin outcome, coin balance, and unlock state must be **identical in source of truth** across platforms — a player switching from phone to web should see the same balance. This means almost none of the "mechanics" logic actually lives in the Flutter client; the client renders state, the server owns it.

### 1.1 Server-authoritative RNG

```
Client                      Server (Supabase Postgres)
  |-- RPC spin_reels ------->|
  |                             |-- validate session / wallet row lock
  |                             |-- run RNG (server-side random())
  |                             |-- compute payout + atomic balance update
  |                             |-- persist spin_log + wallet_ledger
  |<-- reel result + new balance|
  |-- animate reels locally     |
```

**Why server-side:** if RNG lived in the Flutter client, a jailbroken/rooted device or a modified APK could alter odds. Keeping it server-side also gives you an auditable log if a regulator, app store reviewer, or disputing player ever asks "prove this was fair."

- Implemented as the `spin_reels` Postgres function (`supabase_schema.sql`), called from `SpinService.spinReels()`.
- Log every spin: `user_id, timestamp, wallet_id, bet, payout, reels, balance_after`. Append-only table, never mutated — this is your fairness evidence.
- Payout table (symbol combinations → payout) is versioned in the `remote_config` table.

### 1.2 Coin ledger (single source of truth)

- One `wallets` table per user: `balance`, `lifetime_earned`, `lifetime_spent`, `lifetime_purchased`.
- Every balance change goes through the `wallet_ledger` table (spin result, daily bonus, IAP credit, ad-reward credit). `spin_reels` performs this atomically.
- Cross-device sync: client asks for balance via `WalletService.getBalance()` and listens via Supabase Realtime.

### 1.3 Feature flags / remote config

Use the `remote_config` table for anything that might need to change per region or per store without a resubmission:

- `spend_limit_enabled`, `daily_spend_cap_default`
- `rewarded_ad_daily_cap`
- `region_blocklist` (jurisdictions where the app must not offer IAP or must show a different build)
- `disclosure_text_version`

This matters because iOS review timelines are slow (days), and compliance requirements are the thing most likely to change on short notice.

Access via `ConfigService.getString()`, `getInt()`, `getBool()`, or `getStringList()`.

---

## 2. iOS-Specific Mechanics

### 2.1 In-App Purchase flow (StoreKit via `in_app_purchase`)

```dart
// Simplified purchase flow
final purchaseStream = InAppPurchase.instance.purchaseStream;
purchaseStream.listen((purchases) async {
  for (final purchase in purchases) {
    if (purchase.status == PurchaseStatus.purchased) {
      // 1. Verify receipt server-side via Supabase Edge Function calling Apple App Store Server API
      final verified = await Supabase.functions.invoke('verify-apple-receipt', body: {
        'receipt': purchase.verificationData.serverVerificationData,
      });
      if (verified.data['verified'] == true) {
        // 2. Spin or wallet credit happens server-side after verification
        await supabase.rpc('credit_wallet_for_purchase', params: {
          'product_id': purchase.productID,
          'amount': verified.data['coins'],
        });
        await InAppPurchase.instance.completePurchase(purchase);
      }
    }
  }
});
```

**Critical:** always verify the receipt server-side against Apple's App Store Server API (or verifyReceipt for legacy integrations) before crediting coins. Client-reported "purchase succeeded" events can be spoofed on jailbroken devices.

### 2.2 App Review considerations (Guideline 4.7 / simulated gambling)

- Apple explicitly reviews apps with slot-machine mechanics + IAP more heavily. Have ready for review:
  - Screenshot/text disclosure: "This game does not offer real money gambling or an opportunity to win real money."
  - Age rating set to 17+ regardless of content rating tool defaults.
  - No "buy coins to keep playing" wall immediately after free coins run out (this exact pattern is cited in ongoing litigation — Apple reviewers are aware of it).
  - Keep a build note ready explaining the cosmetic-only nature of purchases if you get a reviewer question.

### 2.3 iOS-specific coin/session logic

- Use `flutter_local_notifications` + APNs for daily streak reminders — but cap frequency (e.g. max 1/day) since Apple penalizes notification spam in review.
- Handle app backgrounding carefully: if a spin animation is mid-flight when the app backgrounds, resume from server state on foreground rather than replaying a client-side guess — prevents desync exploits.

---

## 3. Android-Specific Mechanics

### 3.1 In-App Purchase flow (Google Play Billing via `in_app_purchase`)

Same package, different backend verification path:

```dart
final verified = await backend.verifyGooglePlayPurchase(
  purchase.verificationData.serverVerificationData,
);
```

- Verify via Google Play Developer API (purchases.products.get) server-side — same rationale as iOS: never trust the client's "purchase complete" signal alone.
- Handle **purchase acknowledgment** within 3 days — Google Play auto-refunds unacknowledged purchases, which is a common bug source if your credit-then-acknowledge order is wrong.

### 3.2 Play Store review considerations

- Google's simulated gambling policy is similar to Apple's but slightly more automated in enforcement — policy violations are often caught by their ML review rather than a human, so the disclosure text needs to appear in **both** the app metadata (store listing) and in-app, not just in-app.
- Content rating questionnaire: answer the "simulated gambling" question truthfully — under-declaring gets apps pulled retroactively, which is worse than a slower initial review.

### 3.3 Android-specific coin/session logic

- Android fragmentation means test on a range of API levels for the spin animation (older devices may need a reduced-particle-effect fallback) — not a compliance issue, just a UX one worth flagging for your Week 3/4 QA phase.
- Play Integrity API (successor to SafetyNet) — worth integrating to detect rooted devices attempting to tamper with local state, paired with your server-authoritative RNG.

---

## 4. Web-Specific Mechanics

Web is the most flexible but also the most exposed platform — no app-store gatekeeper means **you** own all age-verification and jurisdiction-gating responsibility. This is precisely the gap several 2026 lawsuits (Baltimore v. social casino operators, Illinois Gaming Board vs. Stake.us) point to as evidence of inadequate safeguards.

### 4.1 Payments (no native IAP support on web)

- `in_app_purchase` doesn't support web — use Stripe (or a similar processor) directly.
- Server-side flow:

```
  Client -> POST /create-checkout-session -> Stripe Checkout
  Stripe webhook -> your backend -> verify signature -> credit wallet ledger
```

- Never credit coins from a client-side "payment succeeded" redirect alone — always confirm via the Stripe webhook server-side (redirect-based confirmation can be spoofed by URL manipulation).

### 4.2 Jurisdiction & age gating (the part app stores usually do for you)

- IP-based geolocation check on session start against your `region_blocklist` remote config — block or redirect users in jurisdictions where this content is restricted (e.g. Washington State precedent, several other US states with active litigation).
- Explicit age-gate (date-of-birth entry, not just a checkbox) before first spin, logged with timestamp for audit purposes.
- Consider a rate-limited "self-declared region" fallback for VPN users, but log discrepancies between IP-region and declared-region for your own risk monitoring — this is the kind of due-diligence record that matters if you're ever asked to show you took reasonable steps.

### 4.3 Web-specific session logic

- No app-store review buffer means a bad deploy goes live immediately — put your disclosure text and spend-limit features behind the same remote config flags as mobile, but test the web build's flag response an extra time since there's no review gate to catch config mistakes before real users see them.
- Local storage: do **not** use browser localStorage for wallet/balance — same reasoning as the artifact sandbox restriction; balance must always come from the server ledger, otherwise a browser dev-tools edit becomes a free-coins exploit.

---

## 5. Cross-Platform Sync Summary

Concern | iOS | Android | Web
--- | --- | --- | ---
Purchase verification | Apple verifyReceipt / App Store Server API | Google Play Developer API | Stripe webhook
RNG | Server-side (shared) | Server-side (shared) | Server-side (shared)
Age/region gating | App Store review + in-app | Play Store review + in-app | **You own this entirely** — IP + declared age
Tamper detection | Jailbreak detection (optional) | Play Integrity API | Rate limiting + anomaly detection on wallet ledger
Notification cadence | APNs, capped | FCM, capped | Web push (optional), capped

---

## Current Implementation Status

The Flutter app now has the required service layer and Supabase-backed core gameplay path:

- `WalletService`, `SpinService`, `AuthService`, and `ConfigService` exist under `lib/src/services/`.
- The client calls the `spin_reels` Postgres RPC for slot outcomes instead of calculating RNG locally.
- The database migration is stored at `supabase/migrations/20260708155014_app_requirements_schema.sql`.
- The migration has been pushed to the linked Supabase `spinora` project.
- The detailed checklist is maintained in `docs/IMPLEMENTATION_TRACKER.md`.

Remaining work is mostly platform/backend completion: purchase verification Edge Functions, Stripe web checkout/webhook handling, IP geolocation gating, store-console disclosures, anti-tamper integrations, and QA.
