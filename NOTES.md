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

## Lottie and Rive assets (source and licence)

_To be filled in Part 5._
