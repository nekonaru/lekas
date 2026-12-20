import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/core/components/animated_progress.dart';
import 'package:lekas/core/components/empty_state.dart';
import 'package:lekas/core/components/flip_card.dart';
import 'package:lekas/core/components/motion.dart';
import 'package:lekas/core/components/skeleton.dart';
import 'package:lekas/core/design_tokens.dart';

/// Motion components share one curve, always settle, and become instant
/// when the OS asks for reduced motion.
Widget host(Widget child, {bool reduce = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduce),
      child: MaterialApp(home: Scaffold(body: child)),
    );

void main() {
  testWidgets('FadeSlideIn settles and returns a bare child when reduced',
      (tester) async {
    await tester.pumpWidget(host(
      const FadeSlideIn(index: 3, child: Text('row')),
    ));
    await tester.pumpAndSettle();
    expect(find.text('row'), findsOneWidget);
    expect(find.byType(FadeSlideIn), findsOneWidget);

    await tester.pumpWidget(host(
      const FadeSlideIn(index: 3, child: Text('row')),
      reduce: true,
    ));
    expect(find.byType(TweenAnimationBuilder<double>), findsNothing);

    // Deep rows skip the entrance entirely, so a recycled row never
    // re-animates when it scrolls back into view.
    await tester.pumpWidget(host(
      const FadeSlideIn(index: kMaxAnimatedRows, child: Text('row')),
    ));
    expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
  });

  testWidgets('PressScale skips the animated layer when reduced',
      (tester) async {
    await tester.pumpWidget(host(
      const PressScale(child: Text('tap')),
      reduce: true,
    ));
    expect(find.byType(AnimatedScale), findsNothing);

    await tester.pumpWidget(host(const PressScale(child: Text('tap'))));
    expect(find.byType(AnimatedScale), findsOneWidget);
  });

  testWidgets('FlipCard flips instantly when reduced', (tester) async {
    await tester.pumpWidget(host(
      const FlipCard(
        front: Text('front'),
        back: Text('back'),
        color: Colors.indigo,
      ),
      reduce: true,
    ));
    await tester.tap(find.byType(FlipCard));
    await tester.pump();
    expect(find.text('back'), findsOneWidget);
  });

  testWidgets('motionDuration drops to zero only when reduced',
      (tester) async {
    late Duration normal;
    late Duration reduced;
    await tester.pumpWidget(host(Builder(builder: (context) {
      normal = motionDuration(context, AppMotionSpec.normal);
      return const SizedBox();
    })));
    await tester.pumpWidget(host(
      Builder(builder: (context) {
        reduced = motionDuration(context, AppMotionSpec.normal);
        return const SizedBox();
      }),
      reduce: true,
    ));
    expect(normal, AppMotionSpec.normal);
    expect(reduced, Duration.zero);
  });

  testWidgets('EmptyState shows its final frame directly when reduced',
      (tester) async {
    await tester.pumpWidget(
      host(const EmptyState(message: 'kosong', icon: Icons.inbox)),
    );
    await tester.pumpAndSettle();
    expect(find.text('kosong'), findsOneWidget);

    // A fresh key forces a brand new element born under reduced motion,
    // so the no-ticker-at-all path and its dispose are covered too.
    await tester.pumpWidget(host(
      const EmptyState(
        key: ValueKey('reduced'),
        message: 'kosong',
        icon: Icons.inbox,
      ),
      reduce: true,
    ));
    expect(find.text('kosong'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(EmptyState),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(EmptyState),
        matching: find.byType(ScaleTransition),
      ),
      findsNothing,
    );
  });

  testWidgets('SkeletonList settles and is static when reduced',
      (tester) async {
    await tester.pumpWidget(host(const SkeletonList(rows: 3)));
    await tester.pumpAndSettle();
    expect(find.byType(SkeletonBox), findsNWidgets(9));

    await tester.pumpWidget(host(const SkeletonList(rows: 3), reduce: true));
    expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
  });

  testWidgets('AnimatedProgressRing settles at the target', (tester) async {
    await tester.pumpWidget(
      host(const AnimatedProgressRing(value: 0.75, center: '75%')),
    );
    await tester.pumpAndSettle();
    expect(find.text('75%'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  test('every staggered entrance stays below 400 ms', () {
    for (var step = 0; step <= AppMotionSpec.maxStaggerSteps; step++) {
      expect(
        AppMotionSpec.staggered(step).inMilliseconds,
        lessThanOrEqualTo(400),
      );
    }
  });
}
