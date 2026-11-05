import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/features/assistant/presentation/journey_assistant_screen.dart';
import 'package:jelajah_nusantara/shared/state/demo_persistence.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  testWidgets('assistant renders and responds locally on a compact viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(body: JourneyAssistantScreen()),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Journey Assistant'), findsOneWidget);
    expect(find.text('Loko · siap membantu'), findsOneWidget);
    expect(
      find.byKey(const Key('assistant-smart-journey-context')),
      findsOneWidget,
    );
    expect(find.textContaining('Kuliner'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Taksaka'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Taksaka'), findsOneWidget);
    await tester.tap(find.text('Taksaka'));
    await tester.pump();
    expect(
      container
          .read(demoControllerProvider)
          .engagementEvents
          .map((event) => event.name),
      contains(EngagementEventNames.assistantRecommendationViewed),
    );
    expect(tester.takeException(), isNull);

    expect(find.byKey(const Key('assistant-demo-data-label')), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Kapan tiba di Purwokerto?');
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pump();

    expect(find.byKey(const Key('assistant-typing')), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);

    await tester.pump(const Duration(milliseconds: 1250));

    expect(find.byKey(const Key('assistant-typing')), findsNothing);
    expect(find.textContaining('Access by KAI'), findsWidgets);
    expect(find.textContaining('14 menit'), findsNothing);
    expect(find.textContaining('Platform 1'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);

    final countBeforeReplay = container
        .read(demoControllerProvider)
        .assistantMessages
        .length;
    await tester.tap(find.byTooltip('Opsi lainnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Putar ulang intro'));
    await tester.pump(const Duration(seconds: 2));
    expect(
      container.read(demoControllerProvider).assistantMessages,
      hasLength(countBeforeReplay),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('pending reply completes when assistant route is disposed', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(body: JourneyAssistantScreen()),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.enterText(find.byType(TextField), 'Bagaimana pesan makan?');
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      container.read(demoControllerProvider).assistantMessages.last.status.name,
      'typing',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    final messages = container.read(demoControllerProvider).assistantMessages;
    expect(messages.last.status.name, 'delivered');
    expect(messages.last.text, contains('Railfood'));
  });

  for (final size in <Size>[const Size(390, 844), const Size(430, 932)]) {
    testWidgets(
      'assistant is overflow-free with reduced motion at ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(size: size, disableAnimations: true),
                child: const Scaffold(body: JourneyAssistantScreen()),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Journey Assistant'), findsOneWidget);
        expect(find.text('Taksaka'), findsOneWidget);
        expect(find.byKey(const Key('intro-typing')), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.scrollUntilVisible(
          find.text('Cek jadwal aktual'),
          240,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Cek jadwal aktual'));
        await tester.pumpAndSettle();

        expect(find.text('Tentang data perjalanan'), findsOneWidget);
        expect(find.textContaining('Access by KAI'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
