import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  Widget _page() => switch (_tab) {
    0 => const Inbox(key: ValueKey('inbox')),
    1 => const Starred(key: ValueKey('starred')),
    _ => const Onboarding(key: ValueKey('onboarding')),
  };

  // T13: a dialog that fades and scales in.
  void _openDialog() {
    showModal<void>(
      context: context,
      configuration: const FadeScaleTransitionConfiguration(),
      builder: (context) => AlertDialog(
        title: const Text('Fade and scale'),
        content: const Text(
          'showModal + FadeScaleTransitionConfiguration: the Material pattern '
          'for elements that enter or leave inside the current screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-canned (Material motion)'),
        actions: [
          IconButton(
            tooltip: 'Open dialog',
            icon: const Icon(Icons.info_outline),
            onPressed: _openDialog,
          ),
        ],
      ),
      body: PageTransitionSwitcher(
        // 3.
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: _page(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
          NavigationDestination(icon: Icon(Icons.school), label: 'Onboarding'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      for (var i = 1; i <= 5; i++)
        OpenContainer(
          // 4.
          // The transparent Material gives the ListTile a Material to paint
          // on: behind FadeThroughTransition's fill colour, and during the
          // container transform, when the tile is drawn in the Overlay.
          closedBuilder: (context, open) => Material(
            type: MaterialType.transparency,
            child: ListTile(title: Text('Message $i'), onTap: open),
          ),
          openBuilder: (context, close) => Scaffold(
            appBar: AppBar(title: Text('Message $i')),
            body: const Center(child: Text('The tile grew into this page.')),
          ),
        ),
    ],
  );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('No starred messages'));
}

/// T13: a three-step onboarding with SharedAxisTransition (horizontal).
class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  static const _steps = [
    (Icons.waving_hand, 'Welcome', 'Motion Lab shows ten kinds of animation.'),
    (Icons.touch_app, 'Tap around', 'Every demo reacts to taps and drags.'),
    (Icons.rocket_launch, 'Ready', 'Pick a demo from the home list.'),
  ];

  int _step = 0;
  bool _goingBack = false;

  void _go(int delta) => setState(() {
    _goingBack = delta < 0;
    _step += delta;
  });

  @override
  Widget build(BuildContext context) {
    final (icon, title, body) = _steps[_step];
    return Column(
      children: [
        Expanded(
          child: PageTransitionSwitcher(
            reverse: _goingBack, // Back slides the other way
            transitionBuilder: (child, primary, secondary) =>
                SharedAxisTransition(
                  animation: primary,
                  secondaryAnimation: secondary,
                  transitionType: SharedAxisTransitionType.horizontal,
                  child: child,
                ),
            child: Center(
              key: ValueKey(_step),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 72),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(body, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              TextButton(
                onPressed: _step > 0 ? () => _go(-1) : null,
                child: const Text('Back'),
              ),
              const Spacer(),
              Text('${_step + 1} / ${_steps.length}'),
              const Spacer(),
              FilledButton(
                onPressed: _step < _steps.length - 1 ? () => _go(1) : null,
                child: const Text('Next'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
