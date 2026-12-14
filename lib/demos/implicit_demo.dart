import 'package:flutter/material.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});
  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              // 1.
              curve: Curves.easeInOut,
              width: _big ? 220 : 100,
              // 2.
              height: _big ? 220 : 100,
              decoration: BoxDecoration(
                color: _big ? Colors.teal : Colors.orange,
                borderRadius: BorderRadius.circular(_big ? 48 : 8),
              ),
            ),
            const SizedBox(height: 24),
            AnimatedOpacity(
              opacity: _big ? 1.0 : 0.2,
              duration: const Duration(milliseconds: 400),
              child: const Text('Hello, motion!'),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _big = !_big),
        // 3.
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
