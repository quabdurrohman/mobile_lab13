# Motion Lab — Lab 13 notes

## Part 1 · Setup and the ten types

**1. First question of the implicit-vs-explicit decision tree (docs.flutter.dev/ui/animations)**
"Is my animation more like a drawing?" If yes (something a designer would draw), use a
designer tool such as Lottie or Rive. Only if no does the tree go on to ask about
implicit vs explicit animations.

**2. Which three rows of T2 are really uses of a controller (explicit) even if you never create one?**
- 3 · Pre-canned (`OpenContainer`, `FadeThroughTransition`): the `animations` package and the
  route run the controller for you.
- 8 · Shared element (`Hero`): the route transition's controller drives the flight.
- 10 · Animated list (`AnimatedList`): the list state makes one controller per inserted or removed item.

**3. With `timeDilation = 5.0`, which built-in animation that I did not write also became slow?**
The page transition when `Navigator.push` opens a demo (the `MaterialPageRoute` slide/zoom in and
the pop back), plus the ink ripple on the tapped `ListTile`. `timeDilation` slows every ticker in
the app, not only ours.

## Part 2 · Implicit and tween animations

**T4: what `Curves.easeOutBack` adds (on `AnimatedAlign`)**
The box goes slightly past its new position and then settles back. That small overshoot makes
the move feel springy and alive, where `easeInOut` simply stops.

**T5: what breaks without `ValueKey(count)`**
`AnimatedSwitcher` only animates when it sees a *different* child. Without the key, the old and
new `Text` have the same type and no key, so Flutter treats them as the same widget and just
updates its text. The number then changes instantly, with no fade and no scale.

**Tap the FAB twice quickly while the box is growing.**
It turns around smoothly from where it is now. It doesn't jump or restart. An implicit
animation always starts from the value currently on screen and animates toward the new target.

**`begin: 0` → `begin: 0.5` in the tween demo.**
`begin` is used only on the first build: when the screen opens, the logo animates from 0.5 to the
first `end` (0). After that `begin` is ignored, and each new `end` animates from the current value.

**Which curve in T6 makes the logo go past its end point and come back?**
`elasticOut`. It returns values above 1.0 before settling, so the logo shoots past the end and
wobbles back. It is still a tween between two values: the curve only reshapes *time*
(t → curve(t)), and the tween extrapolates for t > 1.

## Part 3 · Explicit, staggered and physics animations

**Press Repeat, comment out `_controller.dispose()`, go back. What error appears, and which line causes it?**
The console shows:
`_ExplicitDemoState#xxxxx(ticker active) was disposed with an active Ticker.`
It explains that the State made a `Ticker` through `SingleTickerProviderStateMixin`, and that
Ticker was still running when the State was disposed. The cause is the controller made with
`vsync: this` that is never disposed: `repeat()` keeps its ticker running forever, and with the
`_controller.dispose()` line commented out, nothing stops it.

**`damping: 12` → `damping: 30`.**
With 12 the card shoots past the centre and wobbles a few times before it stops (underdamped).
With 30 it slides back slowly and stops at the centre without passing it (overdamped).
Critical damping = 2 × √(stiffness × mass) = 2 × √(180 × 1) ≈ **26.8**. Any damping ≥ 26.8
gives no overshoot.

**Which parts of the staggered animation run at the same time? Make them strictly sequential.**
- width `Interval(0.25, 0.6)` and border radius `Interval(0.5, 0.8)` overlap during 0.5–0.6;
- border radius `Interval(0.5, 0.8)` and colour `Interval(0.75, 1.0)` overlap during 0.75–0.8.

Strictly one after another: opacity `0.0–0.25`, width `0.25–0.5`, radius `0.5–0.75`,
colour `0.75–1.0`.

**Why `AnimatedBuilder` and not `setState` inside `addListener`?**
`AnimatedBuilder` rebuilds only its own `builder` subtree on each frame, and the rest of the
screen (Scaffold, AppBar, buttons) is left alone. `setState` in a listener rebuilds the State's whole
`build()` every frame. The physics demo uses `setState` because the drag also changes
`_dragAlignment`, which is State that the gesture code writes to.

## Part 4 · Hero, Material motion and animated lists

**T14.5: the shopping list with `AnimatedGrid` (two columns). What changed in the code?**
Very little. The insert/remove calls are the same (`insertItem`, `removeItem` with a builder).
What changed:
- the key type: `GlobalKey<AnimatedGridState>` instead of `GlobalKey<AnimatedListState>`;
- `AnimatedGrid` needs a `gridDelegate`
  (`SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2)`);
- the remove animation: `SizeTransition` shrinks the row's height, which looks wrong in a grid
  cell, so in grid mode I use `ScaleTransition` (plus the same fade);
- the two states share no public type, so the helper has to choose `_gridKey` or `_listKey`.

**Two Heroes on the same screen with the same tag: what error, and when?**
Nothing happens while the screen is only shown. The error comes the moment a navigation starts
(push or pop), when Flutter collects the Heroes of each route:
`There are multiple heroes that share the same tag within a subtree.` Within each route
subtree every `Hero` must have a unique tag.

**Why does `removeItem` need a builder when the item is already gone from `_items`?**
The row must stay on screen while it animates out, but the data is already gone, so the list
can't build it from `_items[index]` any more. The builder captures the removed value and is
called on every frame of the exit animation (animation goes 1 → 0). That's how the row still
shows its own name ("removing…") while it fades and shrinks.

**`FadeThroughTransition` or `SharedAxisTransition`: which says "these screens are next to each other"?**
`SharedAxisTransition`. Both screens move along one axis, which shows a spatial or step
relationship. I use it for the three onboarding steps (Back/Next). `FadeThroughTransition` is for
screens with no spatial relation. I use it for the bottom navigation tabs (Inbox / Starred / Onboarding).

## Part 5 · Custom and designer-made animations

**Remove `super(repaint: progress)` and run. What stops? Why doesn't `shouldRepaint → true` fix it?**
The wave freezes on its first frame. The controller still ticks, but nothing tells the painter
to paint again. `shouldRepaint` is only asked when the `CustomPaint` widget is **rebuilt with a
new painter object**. The ticking controller doesn't rebuild anything (no `setState`), so
`shouldRepaint` is never called, whatever it returns. `repaint: progress` makes the
render object listen to the animation and repaint on every tick, without any rebuild.

**Lottie JSON: `fr`, `ip`, `op` and the length.**
Length in seconds = (`op` − `ip`) / `fr`.
For `like.json`: `fr` = 60, `ip` = 0, `op` = 238 → (238 − 0) / 60 ≈ **3.97 s**.
`composition.duration` from the `lottie` package = **3967 ms**, so it matches.

**One thing a Rive state machine can do that a Lottie file cannot.**
React to inputs while it runs. The state machine has states, transitions and conditions inside
the file, and the app drives them with inputs (here the `bump` trigger makes the vehicle bump).
A Lottie file is one fixed timeline: we can only play, reverse, stop or seek it.

**When is a `CustomPainter` a better choice than a Lottie file?**
- **File size:** a painter is a few lines of code, with no asset to download or bundle.
- **Theme colours:** it can read `Theme.of(context).colorScheme` at runtime, so it follows
  light/dark mode and the seed colour. Lottie colours are baked into the JSON.
- **Drawing from data:** a progress ring, a chart or a wave height comes from live values
  (`RingPainter(0.75)`). A Lottie file can only replay what the designer drew.

## Checkpoint questions

**1. Trace one frame of the explicit demo, from screen refresh to rotated logo.**
1. The screen refresh (vsync) reaches the engine, and `SchedulerBinding.handleBeginFrame` runs
   the frame callbacks.
2. **`Ticker`**: made by `SingleTickerProviderStateMixin` when the controller is created with
   `vsync: this` in `lib/demos/explicit_demo.dart` (class from `flutter/scheduler.dart`). It calls
   the controller with the elapsed time.
3. **`AnimationController`** (field `_controller`, `explicit_demo.dart`): turns the elapsed time
   into a linear value 0..1 and notifies its listeners.
4. **`CurvedAnimation`** (field `_turns`, `explicit_demo.dart`): reads the parent's value and
   applies `Curves.easeInOut`.
5. **`RotationTransition`** (created in `build()` of `explicit_demo.dart`): an `AnimatedWidget`
   listening to `_turns`. It rebuilds only itself, setting a new rotation matrix on its `Transform`.
6. **Render object `RenderTransform`** (created by that `Transform` inside the Flutter framework,
   `widgets/transitions.dart`): gets the new matrix, is marked for paint, and in the same frame's
   paint phase draws the `FlutterLogo` rotated. The layer tree is sent to the engine and rasterised.

**2. Implicit or explicit: one demo each, and when to switch.**
- *Implicit*: `ImplicitDemo`. A tap only changes a target (size, colour, opacity), and the widget
  animates there by itself. Little code, no controller, nothing to dispose.
- *Explicit*: `ExplicitDemo` / `StaggeredDemo`. I need forward, reverse, repeat, stop and scrub,
  a status listener, or several animations on one timeline.
- Switch to explicit when you need to control playback (repeat, pause, scrub), react to status,
  stagger or chain, or run physics. Switch back to implicit when all you need is "go to this new
  value".

**3. What does a `Tween` decide, and what does a `Curve` decide?**
The `Tween` decides **which values** (the range: from 100 to 200). The `Curve` decides **how fast
over time** (it maps time 0..1 to progress 0..1). For `Tween<double>(begin: 100, end: 200)` at
half the duration:
- `Curves.linear` → **150**
- `Curves.easeIn` → **≈ 131.6**, so **smaller**: easeIn starts slowly and is less than halfway at half time.

**4. What does a `Hero` need to find its partner, and what does `AnimatedList` need?**
- A `Hero` needs **the same `tag` on the old route and the new route**, and only one Hero per
  tag on each route. If the tag is missing or different there is no flight, and the widget just
  appears with the page transition. With a duplicate tag on one route, navigation throws.
- `AnimatedList` needs **an `insertItem`/`removeItem` call for every change to the data, at the
  same index**. If one is missing or the index is wrong, the list's count no longer matches the
  data: it shows the wrong item, an item appears without animation, or it throws a `RangeError`.

**5. Why must every `AnimationController` be disposed, and why is `vsync` required?**
- **dispose**: the controller owns a `Ticker`. If it's not disposed, the ticker keeps running
  after the State is gone. That's the bug *"disposed with an active Ticker"*, plus wasted CPU,
  battery and memory.
- **vsync**: it supplies the `Ticker`, which ties the animation to the screen refresh (one value
  per frame) and **mutes it while the screen is not visible** (`TickerMode`). Without it,
  animations on hidden routes would keep running and burning battery.

## Lottie and Rive assets (source and licence)

| File | Source | Licence |
|---|---|---|
| `assets/rive/vehicles.riv` | https://cdn.rive.app/animations/vehicles.riv. Rive's official sample file, used in the `rive-flutter` runtime examples. Artboard with state machine `bumpy` and trigger input `bump`. | Rive sample for the `rive-flutter` examples (repository under the MIT licence) |
| `assets/lottie/like.json` | "Heart Click Button Action Animation" by MJ (Gouse) Mohiddin on LottieFiles: https://lottiefiles.com/free-animation/heart-click-button-action-animation-OoDQSZYk1m. Downloaded as `.lottie` from the page; `like.json` is the animation JSON taken out of it, unchanged. | Free to use under the Lottie Simple License (as stated on the LottieFiles page) |
