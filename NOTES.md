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

## Lottie and Rive assets (source and licence)

_To be filled in Part 5._
