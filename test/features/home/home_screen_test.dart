import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/data/models/engagement.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  testWidgets('selected Home artwork is bundled', (tester) async {
    final header = await rootBundle.load(
      'assets/images/home/home_header_scene.webp',
    );
    final banner = await rootBundle.load(
      'assets/images/home/jelajah_promo_train.webp',
    );

    expect(header.lengthInBytes, greaterThan(20000));
    expect(banner.lengthInBytes, greaterThan(50000));
  });

  for (final size in [
    const Size(360, 800),
    const Size(390, 844),
    const Size(430, 932),
  ]) {
    testWidgets(
      'Home artwork remains readable at ${size.width}x${size.height}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const ProviderScope(child: JelajahApp()));
        await tester.pumpAndSettle();

        expect(find.text('Good Morning,'), findsOneWidget);
        expect(find.text('Rina'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName ==
                    'assets/images/home/home_header_scene.webp',
          ),
          findsOneWidget,
        );

        await tester.scrollUntilVisible(
          find.text('Every journey becomes\npart of your story.'),
          260,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName ==
                    'assets/images/home/jelajah_promo_train.webp',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Home header reserves Android status-bar inset', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);

    await tester.pumpWidget(const ProviderScope(child: JelajahApp()));
    await tester.pumpAndSettle();

    final baseHeaderRect = tester.getRect(find.byKey(const Key('home-header')));
    final baseNameRect = tester.getRect(find.text('Rina').first);
    final basePayCardRect = tester.getRect(
      find.byKey(const Key('home-pay-card')),
    );

    tester.view.padding = const FakeViewPadding(top: 44);
    tester.view.viewPadding = const FakeViewPadding(top: 44);
    await tester.pumpAndSettle();

    final insetHeaderRect = tester.getRect(
      find.byKey(const Key('home-header')),
    );
    final insetNameRect = tester.getRect(find.text('Rina').first);
    final insetPayCardRect = tester.getRect(
      find.byKey(const Key('home-pay-card')),
    );

    expect(insetHeaderRect.height - baseHeaderRect.height, 44);
    expect(insetNameRect.bottom - baseNameRect.bottom, 44);
    expect(insetPayCardRect.top - basePayCardRect.top, 44);
    expect(
      insetPayCardRect.top - insetNameRect.bottom,
      closeTo(basePayCardRect.top - baseNameRect.bottom, .01),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home utility controls retain deterministic feedback', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: JelajahApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Cart'));
    await tester.pump();
    expect(find.text('Cart is outside this prototype.'), findsOneWidget);

    await tester.tap(find.text('Pay'));
    await tester.pump();
    expect(find.text('KAI Pay balance: Rp0.'), findsOneWidget);

    await tester.tap(find.text('Intercity'));
    await tester.pump();
    expect(
      find.text('Intercity schedules are outside this demo.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('completed journey offers wallet and saveable Bandung idea', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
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
    router.go(AppRoutes.homePath);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Cerita perjalanan selesai'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Lihat reward'), findsOneWidget);
    await tester.tap(find.byKey(const Key('save-bandung-inspiration')));
    await tester.pumpAndSettle();

    expect(find.text('Tersimpan'), findsOneWidget);
    expect(
      container.read(demoControllerProvider).savedJourneyIdeaIds,
      contains(bandungJourneyIdea.id),
    );
    expect(tester.takeException(), isNull);
  });
}
