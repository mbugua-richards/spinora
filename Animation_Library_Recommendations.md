# Fortune Trail — Animation & Visual Enhancement Recommendations
### Companion to Platform Mechanics & Logic doc | Flutter (iOS / Android / Web)

---

## 1. Recommended stack

| Need | Recommendation | Why |
|---|---|---|
| Reel spin physics | `simple_animations` (lightweight) or Flame (if going deeper) | Sequenced idle → accelerate → decelerate → stop phases without hand-rolled `AnimationController` boilerplate |
| Win-cell pop / shimmer | `flutter_animate` | Chainable, low boilerplate, covers scale + shimmer + glow combos in a few lines |
| Jackpot / chapter-unlock moment | Rive | Designer-authored state-machine animation — highest visual payoff for the least ongoing engineering cost |
| Win confetti | `confetti` | Purpose-built, trivial to trigger on a win event |
| Map parallax + ambient particles | Flame (if adopted) or manual layered `Transform.translate` | Depth on the story map without a full engine if you skip Flame |
| Mascot / character on trail | Spine (optional) | Standard in the slots/casino genre for a character that walks the map; adds real production cost — treat as a stretch goal |
| Splash / hero 3D moment | `model_viewer_plus` | Real glTF/GLB rendering with lighting — good for one rotating trophy/coin, not for the reels themselves |

**Default recommendation if you want to start lean:** `flutter_animate` + Rive covers most of the "realistic and fun" feeling for the lowest engineering cost. Add Flame later only if you specifically want physics-driven reel momentum rather than curve-based animation.

---

## 2. Where each technique applies on-screen

### Story map screen
- **Parallax background** (2-3 layered images/Lottie at different scroll speeds) for depth — sky/mountains far layer, terrain mid layer, foreground foliage near layer.
- **Chapter node pulse** — current node only, `AnimationController` repeating scale + glow. Keep this the *only* looping animation on the map so it reads as meaningful, not decorative.
- **Theme lerp on scroll** — as the player moves along the trail, interpolate background/accent colors between the current and next chapter's `ChapterTheme` (see color/text lerp code from earlier in this conversation) so the world feels continuous rather than a series of hard-cut screens.

### Slot screen
- **Reel spin** — `simple_animations` sequence (idle → accelerate → decelerate → stop-on-server-result). Never compute the outcome client-side; animate to whatever the Supabase `spin_reels` RPC returns.
- **Win-cell pop** — `flutter_animate` scale + shimmer, paired with a glow ring (`BoxShadow`) on winning cells only.
- **Spin button press** — simple `AnimatedScale`, no 3D or particle effects needed here — restraint matters as much as flourish.

### Celebration moments (chapter unlock, jackpot)
- **Rive animation** for the character/coin/trophy state-machine moment.
- **`confetti`** package layered on top for the burst effect.
- Reserve these for genuine milestones (chapter complete, jackpot hit) — if every win gets the full treatment, none of them feel special.

---

## 3. Progressive theming system

Each chapter should carry its own `ChapterTheme` (background, accent, reel frame color, symbol assets, background asset) so that:
- Adding chapters 4–12 is a **data change** (new theme entries in a list), not new screens or new widget trees.
- The map's background can **lerp** between adjacent chapter themes as the player scrolls, rather than hard-cutting.
- The slot screen simply reads the active chapter's theme object to reskin reel colors, symbols, and banner text — same widget tree, different data in.

```dart
class ChapterTheme {
  final Color primaryBg;
  final Color secondaryBg;
  final Color accent;
  final Color reelFrame;
  final String backgroundAsset;
  final List<String> symbolAssets;

  const ChapterTheme({
    required this.primaryBg,
    required this.secondaryBg,
    required this.accent,
    required this.reelFrame,
    required this.backgroundAsset,
    required this.symbolAssets,
  });

  static ChapterTheme lerp(ChapterTheme a, ChapterTheme b, double t) {
    return ChapterTheme(
      primaryBg: Color.lerp(a.primaryBg, b.primaryBg, t)!,
      secondaryBg: Color.lerp(a.secondaryBg, b.secondaryBg, t)!,
      accent: Color.lerp(a.accent, b.accent, t)!,
      reelFrame: Color.lerp(a.reelFrame, b.reelFrame, t)!,
      backgroundAsset: t < 0.5 ? a.backgroundAsset : b.backgroundAsset,
      symbolAssets: t < 0.5 ? a.symbolAssets : b.symbolAssets,
    );
  }
}
```

---

## 4. Fake-3D techniques (no engine required)

For reel spin and win-cell pop specifically, Flutter's `Matrix4` with a perspective entry gives a convincing 3D feel without any 3D engine:

```dart
Transform(
  alignment: Alignment.center,
  transform: Matrix4.identity()
    ..setEntry(3, 2, 0.001)          // perspective — creates the vanishing point
    ..rotateX(sin(animationValue * 2 * pi) * 0.15),
  child: reelCellWidget,
)
```

The `setEntry(3, 2, 0.001)` line is the key trick — without it, any `rotateX`/`rotateY` looks flat; with it, rotations read with real depth.

Use this for the reel roll and win-cell "pop toward camera" effect; reserve actual 3D assets (`model_viewer_plus`, Rive) for the splash/jackpot hero moments where the extra cost is justified.

---

## 5. Restraint guidance (carried over from the UI design brief)

- **Two looping/glow moments max on any single screen** — e.g. map: current-node pulse only; slot screen: spin button glow + winning-cell glow only. Everything else stays flat.
- **One 3D/Rive/particle "hero" moment per major milestone** (chapter unlock, jackpot) — not on every win, or none of them will feel special.
- Prefer `flutter_animate`/`simple_animations` for anything recurring (every spin, every screen); reserve Rive/Flame/3D assets for the handful of moments meant to feel exceptional.

---

## Suggested next step

I can write the actual `simple_animations` (or `flutter_animate`) sequence for the reel-spin cycle — idle → accelerate → decelerate → stop-on-result — wired to accept a result object from your Supabase `spin_reels` RPC, so you have a working starting point to drop into the project.
