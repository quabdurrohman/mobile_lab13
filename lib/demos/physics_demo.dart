import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

// Two controllers now, so TickerProviderStateMixin (not Single...).
class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
  ); // 9.
  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation = const AlwaysStoppedAnimation(
    Alignment.center,
  );

  // T10: a second, bounded controller (0 = top, 1 = floor) for the ball.
  late final AnimationController _drop = AnimationController(vsync: this);
  bool _bounced = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(
      () => setState(() => _dragAlignment = _animation.value),
    );
    _drop.addStatusListener((status) {
      // Gravity finished: the ball hit the floor. Bounce once with a spring.
      if (status == AnimationStatus.completed && !_bounced) {
        _bounced = true;
        const spring = SpringDescription(mass: 1, stiffness: 300, damping: 8);
        _drop.animateWith(SpringSimulation(spring, 1, 1, -1.5));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _drop.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _animation = _controller.drive(
      AlignmentTween(begin: _dragAlignment, end: Alignment.center),
    );
    final velocity = Offset(
      pixelsPerSecond.dx / size.width,
      pixelsPerSecond.dy / size.height,
    ).distance;
    const spring = SpringDescription(
      mass: 1,
      stiffness: 180,
      damping: 12,
    ); // 10.
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity)); // 11.
  }

  void _dropBall() {
    _bounced = false;
    // acceleration 2, from 0 to 1, starting at rest.
    _drop.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring')),
      body: Stack(
        children: [
          GestureDetector(
            onPanDown: (_) => _controller.stop(),
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) =>
                _runSpring(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: FlutterLogo(size: 96),
                ),
              ),
            ),
          ),
          // T10: the falling ball, on the right side of the screen.
          AnimatedBuilder(
            animation: _drop,
            builder: (context, child) => Align(
              alignment: Alignment(0.8, -1 + 2 * _drop.value),
              child: child,
            ),
            child: const CircleAvatar(
              radius: 20,
              backgroundColor: Colors.deepOrange,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _dropBall,
        icon: const Icon(Icons.arrow_downward),
        label: const Text('Drop'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }
}
