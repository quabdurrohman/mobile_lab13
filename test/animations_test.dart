import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/main.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

void main() {
  testWidgets('home list shows the demos', (tester) async {
    await tester.pumpWidget(const MotionLabApp());
    expect(find.text('Motion Lab'), findsOneWidget);
    expect(find.text('1 · Tween'), findsOneWidget);
    expect(find.text('4 · Implicit'), findsOneWidget);
  });

  group('Part 2 · implicit', () {
    testWidgets('box grows from 100 to 220 after a FAB tap', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));
      final box = find.byKey(const ValueKey('box'));
      expect(tester.getSize(box).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // starts the animation
      await tester.pump(const Duration(milliseconds: 300));
      final mid = tester.getSize(box).width;
      expect(mid, greaterThan(100));
      expect(mid, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 220);
    });

    testWidgets('AnimatedOpacity fades to 1.0 after a FAB tap', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));
      final fade = find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fade).opacity.value, 0.2);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1.0);
    });
  });

  group('Part 3 · explicit', () {
    testWidgets('Forward reaches 50 % after one second', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));
      expect(find.text('0 %'), findsOneWidget);

      await tester.tap(find.text('Forward'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('50 %'), findsOneWidget);

      await tester.pumpAndSettle(); // let it finish so no ticker is left
    });

    testWidgets('staggered box ends 200 wide', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));
      final box = find.byKey(const ValueKey('staggered-box'));
      expect(tester.getSize(box).width, 50);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 200);
    });
  });

  group('Part 4 · Hero and list', () {
    testWidgets('list: add Item 4, then delete it', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // first frame: insertItem starts its ticker
      await tester.pump(const Duration(milliseconds: 150)); // half-way in
      expect(find.text('Item 4'), findsOneWidget);
      await tester.pumpAndSettle();

      // Item 4 was inserted at index 0, so its delete button is the first.
      await tester.tap(find.byIcon(Icons.delete).first);
      await tester.pumpAndSettle();
      expect(find.text('Item 4'), findsNothing);
    });

    testWidgets('hero: tapping the first box opens box-0', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: HeroDemo()));

      await tester.tap(find.text('Red'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('box-0')),
        findsOneWidget,
      );
    });
  });

  group('Part 5 · custom', () {
    test('RingPainter repaints only when progress changes', () {
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
    });

    testWidgets('CustomDemo paints a WavePainter for one second', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: CustomDemo()));
      // The controller repeats forever, so pumpAndSettle would time out.
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is WavePainter,
        ),
        findsOneWidget,
      );
    });
  });
}
