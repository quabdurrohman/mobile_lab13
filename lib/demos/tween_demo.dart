import 'dart:math' as math;

import 'package:flutter/material.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  // T6: the curves offered in the picker.
  static const curves = <String, Curve>{
    'linear': Curves.linear,
    'easeIn': Curves.easeIn,
    'easeOutCubic': Curves.easeOutCubic,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
  };

  double _target = 0;
  Curve _curve = Curves.linear;

  void _run(Curve curve) => setState(() {
    _curve = curve;
    _target = _target == 0 ? 1 : 0;
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        // T6: background colour tween, grey -> teal, behind the logo.
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(
            begin: Colors.grey,
            end: _target == 1 ? Colors.teal : Colors.grey,
          ),
          duration: const Duration(seconds: 1),
          builder: (context, color, child) => Container(
            width: 320,
            height: 160,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(24),
            ),
            alignment: Alignment.center,
            child: child,
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _target), // 4.
            duration: const Duration(seconds: 1),
            curve: _curve, // 5.
            builder: (context, value, child) => Transform.translate(
              offset: Offset(value * 160 - 80, 0),
              child: Transform.rotate(angle: value * 2 * math.pi, child: child),
            ),
            child: const FlutterLogo(size: 80), // 6.
          ),
        ),
      ),
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButton<Curve>(
            value: _curve,
            items: [
              for (final e in curves.entries)
                DropdownMenuItem(value: e.value, child: Text(e.key)),
            ],
            onChanged: (curve) {
              if (curve != null) _run(curve);
            },
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => _run(_curve),
            child: const Text('Play'),
          ),
        ],
      ),
    );
  }
}
