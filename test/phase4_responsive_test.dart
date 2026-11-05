import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  for (final size in const [Size(360, 800), Size(430, 932)]) {
    testWidgets(
      'Phase 4 screens remain overflow-free at ${size.width.toInt()} by ${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer();
        addTearDown(container.dispose);
        container.read(demoControllerProvider.notifier).completeJourney();
        final router = container.read(appRouterProvider);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const JelajahApp(),
          ),
        );

        router.go(AppRoutes.jelajahExploreLocation);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Game Perjalanan'),
          500,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);

        router.go(AppRoutes.achievementPath);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Every journey brings a new discovery.'),
          500,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
