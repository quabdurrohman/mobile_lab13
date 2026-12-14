import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});
  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pre-canned (Material motion)')),
      body: PageTransitionSwitcher(
        // 3.
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: _tab == 0
            ? const Inbox(key: ValueKey('inbox'))
            : const Starred(key: ValueKey('starred')),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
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
          closedBuilder: (context, open) =>
              ListTile(title: Text('Message $i'), onTap: open),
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
