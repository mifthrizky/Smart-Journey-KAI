import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';

void main() {
  testWidgets('Phase 3 screens remain overflow-free at 430 by 932', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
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
    await tester.pumpAndSettle();

    expect(find.text('Good Morning,'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Jelajah Nusantara'),
      320,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);

    router.go(AppRoutes.assistantPath);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Cek jadwal aktual'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);

    router.go(AppRoutes.liveJourneyPath);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Simulate arrival in Yogyakarta'),
      360,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });
}
