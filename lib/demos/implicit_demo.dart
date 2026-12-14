import 'package:flutter/material.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // T4: AnimatedAlign moves the box inside a fixed frame.
              // easeOutBack overshoots the target a little, then settles back.
              SizedBox(
                width: 260,
                height: 260,
                child: AnimatedAlign(
                  alignment: _big ? Alignment.center : Alignment.topLeft,
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    key: const ValueKey('box'),
                    duration: const Duration(milliseconds: 600), // 1.
                    curve: Curves.easeInOut,
                    width: _big ? 220 : 100, // 2.
                    height: _big ? 220 : 100,
                    decoration: BoxDecoration(
                      color: _big ? Colors.teal : Colors.orange,
                      borderRadius: BorderRadius.circular(_big ? 48 : 8),
                    ),
                  ),
                ),
              ),
              // T4: AnimatedPadding + AnimatedDefaultTextStyle on the same flag.
              AnimatedPadding(
                padding: EdgeInsets.all(_big ? 24 : 4),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 600),
                  style: TextStyle(
                    fontSize: _big ? 28 : 16,
                    fontWeight: _big ? FontWeight.bold : FontWeight.normal,
                    color: _big ? Colors.teal : Colors.orange,
                  ),
                  child: Text(_big ? 'Big' : 'Small'),
                ),
              ),
              AnimatedOpacity(
                opacity: _big ? 1.0 : 0.2,
                duration: const Duration(milliseconds: 400),
                child: const Text('Hello, motion!'),
              ),
              const SizedBox(height: 24),
              // T5: a changing number. The ValueKey tells AnimatedSwitcher
              // that each number is a new child, so it animates old -> new.
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: Text(
                  '$_count',
                  key: ValueKey(_count),
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: () => setState(() => _count++),
                child: const Text('Count +1'),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _big = !_big), // 3.
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
