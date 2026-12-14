import 'package:flutter/material.dart';

const _radius = BorderRadius.all(Radius.circular(16));

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];
  static const names = ['Red', 'Green', 'Blue', 'Amber'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      HeroDetail(index: i, color: color, name: names[i]),
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'box-$i', // 1.
                    // T12: same ClipRRect radius on both routes, so the
                    // corners stay rounded during the flight.
                    child: ClipRRect(
                      borderRadius: _radius,
                      child: Container(color: color),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: _Label(index: i, name: names[i], big: false),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({
    super.key,
    required this.index,
    required this.color,
    required this.name,
  });

  final int index;
  final Color color;
  final String name;

  String get tag => 'box-$index';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tag)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Hero(
              tag: tag,
              child: ClipRRect(
                borderRadius: _radius,
                child: Container(height: 300, color: color),
              ),
            ), // 2.
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _Label(index: index, name: name, big: true),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Same tag on two routes: Flutter flies the widget between them.',
            ),
          ),
        ],
      ),
    );
  }
}

/// T12: the label flies too. During the flight the Hero child is placed in
/// the Overlay, outside any Material/Scaffold, so we wrap it in a transparent
/// Material to keep the text style (no red underline, correct font).
class _Label extends StatelessWidget {
  const _Label({required this.index, required this.name, required this.big});

  final int index;
  final String name;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Hero(
      tag: 'title-$index',
      child: Material(
        type: MaterialType.transparency,
        child: Text(
          name,
          style: big
              ? theme.headlineMedium
              : theme.titleLarge?.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
