import 'package:flutter/material.dart';

import '../widgets/dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with SingleTickerProviderStateMixin {
  // One repeating controller drives both the wave and the loading dots.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(); // 4.

  int _ringRun = 0; // changing the key restarts the ring animation

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom animation')),
      body: Column(
        children: [
          Expanded(
            child: CustomPaint(
              painter: WavePainter(_controller, Colors.teal),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 24),
          // T16: progress ring, animated from 0 to 0.75.
          TweenAnimationBuilder<double>(
            key: ValueKey(_ringRun),
            tween: Tween<double>(begin: 0, end: 0.75),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => CustomPaint(
              painter: RingPainter(value),
              child: SizedBox.square(
                dimension: 160,
                child: Center(
                  child: Text(
                    '${(value * 100).round()} %',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _ringRun++),
            child: const Text('Replay ring'),
          ),
          const SizedBox(height: 8),
          // T17: loading dots.
          CustomPaint(
            painter: DotsPainter(_controller, Colors.teal),
            size: const Size(90, 24),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
