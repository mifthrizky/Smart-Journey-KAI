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

    final header = tester.widget<Container>(
      find.byKey(const Key('live-journey-header')),
    );
    final headerDecoration = header.decoration! as BoxDecoration;
    final headerRect = tester.getRect(
      find.byKey(const Key('live-journey-header')),
    );
    final backRect = tester.getRect(
      find.byKey(const Key('live-journey-back-button')),
    );
    final titleRect = tester.getRect(
      find.byKey(const Key('live-journey-header-title')),
    );
    final subtitleRect = tester.getRect(
      find.byKey(const Key('live-journey-header-subtitle')),
    );
    final headerArtwork = tester.widget<Image>(
      find.descendant(
        of: find.byKey(const Key('live-journey-header')),
        matching: find.byType(Image),
      ),
    );

    expect(headerRect.height, closeTo(104, 0.1));
    expect(backRect.size, const Size(44, 44));
    expect(titleRect.left, greaterThanOrEqualTo(60));
    expect(subtitleRect.left, closeTo(titleRect.left, .1));
    expect(
      (headerArtwork.image as AssetImage).assetName,
      'assets/images/live_journey/live_header_scene.webp',
    );
    expect(
      headerDecoration.borderRadius,
      const BorderRadius.vertical(bottom: Radius.circular(30)),
    );
    expect(header.clipBehavior, Clip.antiAlias);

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
