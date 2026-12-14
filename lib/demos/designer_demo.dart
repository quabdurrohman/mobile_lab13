import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with SingleTickerProviderStateMixin {
  // T18: our own controller for the Lottie like button.
  late final AnimationController _like = AnimationController(vsync: this); // 5.
  bool _liked = false;

  // T19: the Rive state machine and the one input we drive from Flutter.
  StateMachineController? _rive;
  SMIInput<bool>? _input;

  @override
  void dispose() {
    _like.dispose();
    _rive?.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    _liked ? _like.forward() : _like.reverse();
  }

  // T19: called by RiveAnimation once the artboard is loaded.
  void _onRiveInit(Artboard artboard) {
    // vehicles.riv has a state machine "bumpy" with a trigger "bump".
    // If another file is used, fall back to its first state machine/input.
    var controller = StateMachineController.fromArtboard(artboard, 'bumpy');
    if (controller == null && artboard.stateMachines.isNotEmpty) {
      controller = StateMachineController.fromArtboard(
        artboard,
        artboard.stateMachines.first.name,
      );
    }
    if (controller == null) return;
    artboard.addController(controller);
    _rive = controller;
    setState(() {
      _input =
          controller!.findInput<bool>('bump') ??
          controller.inputs.whereType<SMIInput<bool>>().firstOrNull;
    });
  }

  void _fireInput() {
    final input = _input;
    if (input is SMITrigger) {
      input.fire();
    } else if (input != null) {
      input.value = !input.value; // a bool input: toggle it
    }
  }

  @override
  Widget build(BuildContext context) {
    final input = _input;
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: exported from After Effects as JSON'),
          const SizedBox(height: 8),
          // T18: tap plays the heart forward, a second tap plays it in reverse.
          Center(
            child: InkResponse(
              onTap: _toggleLike,
              radius: 110,
              child: Lottie.asset(
                'assets/lottie/like.json',
                controller: _like,
                height: 200,
                onLoaded: (composition) {
                  _like.duration = composition.duration; // 6.
                },
                errorBuilder: (context, error, stack) => const SizedBox(
                  height: 200,
                  child: Center(
                    child: Text(
                      'Add a heart Lottie file as\nassets/lottie/like.json',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: FilledButton.icon(
              onPressed: _toggleLike,
              icon: Icon(_liked ? Icons.favorite : Icons.favorite_border),
              label: Text(_liked ? 'Liked' : 'Like'),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Rive: a .riv file with its own state machine'),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/vehicles.riv', // 7.
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          Center(
            child: FilledButton(
              onPressed: input == null ? null : _fireInput,
              child: Text(
                input == null ? 'Loading…' : 'Fire "${input.name}" input',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
