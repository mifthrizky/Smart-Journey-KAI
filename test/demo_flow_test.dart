import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  testWidgets('complete pitch flow reaches both playable games', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const JelajahApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Good Morning,'), findsOneWidget);
    await tester.ensureVisible(find.text('Open Live Journey'));
    await tester.tap(find.text('Open Live Journey'));
    await tester.pumpAndSettle();

    expect(find.text('Live Journey'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Simulate arrival in Yogyakarta'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -160));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simulate arrival in Yogyakarta'));
    await tester.pumpAndSettle();

    expect(find.text('ACHIEVEMENT UNLOCKED'), findsOneWidget);
    expect(container.read(demoControllerProvider).distanceKm, 942);
    await tester.tap(find.byTooltip('Close achievement'));
    await tester.pumpAndSettle();

    expect(find.text('942 / 1000 KM'), findsOneWidget);
    await _openYogyakartaStage(tester);
    await tester.tap(find.text('Rail Adventure'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump();

    expect(find.byKey(const Key('rail-adventure-lobby')), findsOneWidget);
    await tester.tap(find.byKey(const Key('rail-start-button')));
    await tester.pump();
    expect(find.textContaining('RAIL ADVENTURE'), findsOneWidget);
    expect(find.byKey(const Key('runner-jump-button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('runner-jump-button')));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.byTooltip('Back to Jelajah Nusantara'));
    await tester.pumpAndSettle();

    await _openYogyakartaStage(tester);
    await tester.tap(find.text('Rail Rush'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump();

    expect(find.byKey(const Key('rail-rush-dashboard')), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali ke Jelajah'));
    await tester.pumpAndSettle();

    expect(find.text('Yogyakarta Stage'), findsOneWidget);
    expect(container.read(demoControllerProvider).isJourneyComplete, isTrue);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _openYogyakartaStage(WidgetTester tester) async {
  final stage = find.text('Yogyakarta Stage');
  await tester.scrollUntilVisible(
    stage,
    450,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
  await tester.pumpAndSettle();
  await tester.tap(stage);
  await tester.pumpAndSettle();
  expect(find.text('Rail Adventure'), findsOneWidget);
  expect(find.text('Rail Rush'), findsOneWidget);
}
