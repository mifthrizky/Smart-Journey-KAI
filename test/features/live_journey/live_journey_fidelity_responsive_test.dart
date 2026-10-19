import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  testWidgets('Live Journey fidelity flow is overflow-free at 390 by 844', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const JelajahApp(),
      ),
    );
    router.go(AppRoutes.liveJourneyPath);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Station Guide'),
      350,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);

    container.read(demoControllerProvider.notifier).completeJourney();
    router.go(AppRoutes.achievementPath);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Every journey brings a new discovery.'),
      500,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('942 / 1,000 KM'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
