import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/main.dart';

void main() {
  testWidgets('home list shows the demos', (tester) async {
    await tester.pumpWidget(const MotionLabApp());
    expect(find.text('Motion Lab'), findsOneWidget);
    expect(find.text('1 · Tween'), findsOneWidget);
    expect(find.text('4 · Implicit'), findsOneWidget);
  });
}
