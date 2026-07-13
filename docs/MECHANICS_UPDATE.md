# Fortune Trail — Mechanics Update Changelog

Last updated: 2026-07-09

## Summary

Added the narrative-mechanics layer from the project design docs into the existing `lib/screens/slot_screen.dart` and `lib/models/chapter_data.dart`, fixed a confirmed `"null"` render bug on the story-map chapter node, replaced non-random RNG with `dart:math` `Random()`, and made the spin button label dynamic per chapter action verb.

---

## Files changed

- `lib/widgets/chapter_node.dart`
- `lib/models/chapter_data.dart`
- `lib/screens/slot_screen.dart`
- `lib/widgets/spin_button.dart`

---

## Bug fixes

### 1 — `_PulsingNode` rendered literal `"null"` text
**File:** `lib/widgets/chapter_node.dart:145`

`_PulsingNode` built this:
```dart
Text('${widget.child.key}', // placeholder for node content
```

Because no `ChapterNode` instances in `story_map_screen.dart` passed a `key`, `widget.child.key` was always `null`, so the active chapter node rendered the string `"null"`.

**Fix:** Replaced `child: node` and `Widget child` with a typed `String label` field, and plumbed `'${chapter.index}'` through from `ChapterNode`. Also wired `VoidCallback? onTap` through instead of swallowing taps.

---

## New mechanics

### 2 — Chapter data model now carries narrative content
**File:** `lib/models/chapter_data.dart`

Added required fields to `Chapter`:
- `String actionVerb`
- `List<String> symbols`
- `Map<String, String> winNarrations`
- `List<String> lossFlavorText`
- `int winsToUnlock`

Populated all 12 chapters with these values per the `Fortune Trail — Narrative & Mechanics Design` doc.

### 3 — Reel symbols are now per-chapter
**File:** `lib/screens/slot_screen.dart:38`

```dart
List<String> get _icons => _currentChapter.symbols;
```

Reel symbols are no longer a hardcoded global list (`['🐚', '🪸', '💎']`). They now come from the active chapter's `symbols` field, so reels reskin automatically when the active chapter changes.

### 4 — Local budget state
**File:** `lib/screens/slot_screen.dart:18`

Added `_balance` with seed `2480`. Each spin:
- deducts `_wager` (50)
- credits payout if won
- disables spin when balance < wager

### 5 — Chapter progression counter
**File:** `lib/screens/slot_screen.dart:21, 93-113`

Added `_chapterWins`. Progress caption now reads:

- Win: `"<actionVerb> again — <remaining> more <actionVerb> to unlock the next trail"`
- Chapter complete: `"<actionVerb> again to celebrate"`

This removes the old hardcoded `"2 more wins to unlock"` text and replaces it with chapter-specific action verbs (`forage`, `trade`, `dive`, etc.).

### 6 — Win narrations and loss flavor text
**File:** `lib/screens/slot_screen.dart:49-58, 72-107, 314-371`

- `_pickWinNarration()` returns a narrative line from the winning symbol when 2+ reels match.
- `_pickFlavor()` returns a loss line on a miss.
- Render order on result:
  1. Narration banner (preferred on matched-symbol wins)
  2. Win payout banner (fallback when narration is null)
  3. Flavor banner (on losses)

### 7 — Spin button label is chapter-driven
**File:** `lib/widgets/spin_button.dart:5-11`

Added optional `String? label`, defaulting to `'SPIN'`. When a label is passed, the button text replaces `"SPIN"` with the chapter's `actionVerb.toUpperCase()` (e.g., `FORAGE`, `TRADE`, `DIVE`).

---

## Code quality fixes

### 8 — Replace clock-based RNG with `dart:math`
**File:** `lib/screens/slot_screen.dart`

Removed:
```dart
int _random(int max) => (DateTime.now().microsecondsSinceEpoch % max);
```

Added:
```dart
import 'dart:math';
final Random _random = Random();
// ...
final isWin = _random.nextBool();
final newReel = List.generate(3, (_) => _icons[_random.nextInt(_icons.length)]);
```

This makes outcomes non-deterministic instead of correlated with system clock.

---

## Static analysis

All files pass `flutter analyze`:
```
Analyzing spinora...
No issues found!
```

---

## Run instructions

```bash
cd C:\Users\USER\spinora\spinora
flutter analyze
```

Or to launch:
```bash
flutter run
```

Expected behavior:
- Story map shows chapter nodes with correct chapter numbers; current node pulses without the word `"null"`.
- Slot screen reel symbols reflect the active chapter.
- Button text reflects the chapter's action verb.
- Balance decreases on spin and is capped when insufficient funds.
- Wins show narrative text or payout; losses show flavor text.
