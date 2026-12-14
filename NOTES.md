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

## Lottie and Rive assets (source and licence)

_To be filled in Part 5._
