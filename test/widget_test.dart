import 'package:custom_animation/main.dart';
import 'package:custom_animation/pages/animation_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder get square => find.byWidgetPredicate(
  (widget) => widget is ColoredBox && widget.color == Colors.orange,
);

void main() {
  testWidgets('Default page shows one centered orange square on white', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(square, findsOneWidget);
    expect(tester.getSize(square), const Size(100, 100));
    expect(tester.getCenter(square), tester.getCenter(find.byType(Scaffold)));
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      Colors.white,
    );
    expect(find.byType(AppBar), findsNothing);
  });

  for (final mode in AnimationMode.values) {
    testWidgets('${mode.name} rotates automatically and repeats', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AnimationWidget(mode: mode)),
        ),
      );

      double rotationComponent() =>
          tester.renderObject(square).getTransformTo(null).storage[1];

      expect(rotationComponent(), closeTo(0, 0.00001));
      await tester.pump(const Duration(milliseconds: 400));
      final firstRotation = rotationComponent();
      expect(firstRotation.abs(), greaterThan(0.01));

      await tester.pump(const Duration(milliseconds: 3600));
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(rotationComponent(), closeTo(firstRotation, 0.00001));
    });
  }

  testWidgets('staggered moves down after rotation', (tester) async {
    await tester.pumpWidget(const MyApp());
    final start = tester.getCenter(square);

    await tester.pump(const Duration(seconds: 2));
    expect(tester.getCenter(square), start);

    await tester.pump(const Duration(milliseconds: 600));
    final midway = tester.getCenter(square);
    expect(midway.dx, closeTo(start.dx, 0.00001));
    expect(midway.dy, closeTo(start.dy + 100, 0.00001));
  });
}
