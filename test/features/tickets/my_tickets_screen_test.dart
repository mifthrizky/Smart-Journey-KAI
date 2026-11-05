import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/features/tickets/presentation/my_tickets_screen.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  testWidgets('ticket back button falls back to Home when opened directly', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const JelajahApp(),
      ),
    );
    router.go(AppRoutes.ticketsPath);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tickets-back-button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tickets-back-button')));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, AppRoutes.homePath);
    expect(find.text('Good Morning,'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in <Size>[
    const Size(360, 800),
    const Size(390, 844),
    const Size(393, 852),
    const Size(430, 932),
  ]) {
    testWidgets(
      'Tiket Saya is overflow-free at ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: Scaffold(body: MyTicketsScreen())),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tiket Saya'), findsOneWidget);
        expect(find.text('Perjalanan Rina · hari ini, 09:00'), findsOneWidget);
        expect(find.text('Gambir'), findsOneWidget);
        expect(find.text('Tepat waktu'), findsOneWidget);
        expect(find.text('Buka perjalanan langsung'), findsOneWidget);
        expect(find.text('Taksaka 84'), findsOneWidget);
        expect(find.byKey(const Key('active-ticket-card')), findsOneWidget);
        expect(find.byKey(const Key('smart-journey-card')), findsOneWidget);

        final headerRect = tester.getRect(
          find.byKey(const Key('tickets-header')),
        );
        final ticketRect = tester.getRect(
          find.byKey(const Key('active-ticket-card')),
        );
        final heroRect = tester.getRect(
          find.byKey(const Key('journey-ticket-hero')),
        );
        final titleRect = tester.getRect(
          find.byKey(const Key('tickets-header-title')),
        );
        final subtitleRect = tester.getRect(
          find.byKey(const Key('tickets-header-subtitle')),
        );
        final statusRect = tester.getRect(
          find.byKey(const Key('tickets-header-status')),
        );
        final subtitleParagraph = tester.renderObject<RenderParagraph>(
          find.byKey(const Key('tickets-header-subtitle')),
        );
        expect(headerRect.height, closeTo(104, 0.1));
        expect(ticketRect.top - headerRect.bottom, closeTo(12, 0.1));
        expect(ticketRect.bottom, lessThanOrEqualTo(heroRect.bottom));
        expect(titleRect.left, greaterThanOrEqualTo(60));
        expect(subtitleRect.left, closeTo(titleRect.left, .1));
        expect(titleRect.right, lessThanOrEqualTo(statusRect.left - 8));
        expect(subtitleRect.right, lessThanOrEqualTo(headerRect.right - 18));
        expect(statusRect.right, lessThanOrEqualTo(headerRect.right - 18));
        expect(
          subtitleParagraph.didExceedMaxLines,
          isFalse,
          reason:
              'subtitle bounds: ${subtitleRect.size}; text: ${subtitleParagraph.textSize}',
        );

        final header = tester.widget<Container>(
          find.byKey(const Key('tickets-header')),
        );
        final backRect = tester.getRect(
          find.byKey(const Key('tickets-back-button')),
        );
        final headerArtwork = tester.widget<Image>(
          find.descendant(
            of: find.byKey(const Key('tickets-header')),
            matching: find.byType(Image),
          ),
        );
        final headerDecoration = header.decoration! as BoxDecoration;
        expect(backRect.size, const Size(44, 44));
        expect(
          (headerArtwork.image as AssetImage).assetName,
          'assets/images/live_journey/live_header_scene.webp',
        );
        expect(
          headerDecoration.borderRadius,
          const BorderRadius.vertical(bottom: Radius.circular(30)),
        );
        expect(header.clipBehavior, Clip.antiAlias);

        final ticket = tester.widget<Container>(
          find.byKey(const Key('active-ticket-card')),
        );
        final decoration = ticket.decoration! as BoxDecoration;
        expect(decoration.borderRadius, BorderRadius.circular(20));
        expect(ticket.clipBehavior, Clip.antiAlias);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Smart Journey setup updates preferences without changing KM', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final distanceBefore = container.read(demoControllerProvider).distanceKm;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: MyTicketsScreen())),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('replay-smart-journey-setup')),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('replay-smart-journey-setup')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('smart-journey-setup-sheet')), findsOneWidget);
    await tester.tap(find.text('Perjalanan tenang'));
    await tester.tap(find.byKey(const Key('setup-arrival-reminder')));
    await tester.tap(find.byKey(const Key('activate-smart-journey')));
    await tester.pumpAndSettle();

    final state = container.read(demoControllerProvider);
    expect(state.smartJourneyPreferences.calmTravel, isTrue);
    expect(state.smartJourneyPreferences.arrivalReminder, isTrue);
    expect(state.arrivalReminderEnabled, isTrue);
    expect(state.distanceKm, distanceBefore);
    expect(tester.takeException(), isNull);
  });

  testWidgets('completed journey uses the finished ticket presentation', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(demoControllerProvider.notifier).completeJourney();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: MyTicketsScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Perjalanan Rina · selesai'), findsOneWidget);
    expect(find.text('Selesai'), findsNWidgets(2));
    expect(find.text('Putar ulang perjalanan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('e-ticket presents explicit non-boarding demo details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: MyTicketsScreen())),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('show-e-ticket-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('e-ticket-sheet')), findsOneWidget);
    expect(find.text('E-ticket perjalanan'), findsOneWidget);
    expect(find.text('JN84YK'), findsNWidgets(2));
    expect(
      find.text('E-ticket demo · tidak berlaku untuk boarding'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('facility items open contextual demo details', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: MyTicketsScreen())),
      ),
    );
    await tester.pumpAndSettle();

    const cases = <(String, String)>[
      ('railfood', 'Pesan dari perjalanan langsung'),
      ('bagasi', 'Informasi barang bawaan'),
      ('wifi', 'Ketersediaan dapat berbeda'),
      ('power', 'Fasilitas dekat kursi'),
    ];
    await tester.drag(
      find.byKey(const Key('my-tickets-scroll')),
      const Offset(0, -650),
    );
    await tester.pumpAndSettle();
    for (final item in cases) {
      await tester.ensureVisible(find.byKey(Key('facility-${item.$1}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('facility-${item.$1}')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('facility-detail-sheet')), findsOneWidget);
      expect(find.text(item.$2), findsOneWidget);
      await tester.tap(find.byTooltip('Tutup detail fasilitas'));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('RailFood detail links to Live Journey', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: AppRoutes.ticketsPath,
      routes: [
        GoRoute(
          path: AppRoutes.ticketsPath,
          builder: (_, _) => const Scaffold(body: MyTicketsScreen()),
        ),
        GoRoute(
          path: AppRoutes.liveJourneyPath,
          builder: (_, _) => const Scaffold(body: Text('Live Journey target')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('my-tickets-scroll')),
      const Offset(0, -650),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('facility-railfood')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('facility-railfood')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('facility-primary-action')));
    await tester.pumpAndSettle();

    expect(find.text('Live Journey target'), findsOneWidget);
    expect(router.canPop(), isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Tiket Saya'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion renders final content immediately', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(body: MyTicketsScreen()),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Tiket Saya'), findsOneWidget);
    expect(find.byKey(const Key('active-ticket-card')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
