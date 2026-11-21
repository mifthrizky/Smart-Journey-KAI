import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';

void main() {
  testWidgets('app starts on Home and shell navigation is usable', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: JelajahApp()));
    await tester.pumpAndSettle();

    expect(find.text('Good Morning,'), findsOneWidget);
    expect(find.text('Rina'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Train'), findsOneWidget);
    expect(find.text('Tiket'), findsOneWidget);
    expect(find.text('Jelajah'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-games-promo-close')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jelajah'));
    await tester.pumpAndSettle();

    expect(find.text('Every kilometre tells a story'), findsOneWidget);
    expect(find.text('Paspor Harian'), findsOneWidget);
    expect(find.text('Misi hari ini'), findsOneWidget);
  });

  testWidgets('unknown route opens the branded recovery page', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const JelajahApp(),
      ),
    );

    router.go('/tidak-ada');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('branded-route-error')), findsOneWidget);
    await tester.tap(find.byKey(const Key('route-error-home-action')));
    await tester.pumpAndSettle();
    expect(find.text('Good Morning,'), findsOneWidget);
  });

  testWidgets('cold start respects the platform route', (tester) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/tickets';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );

    await tester.pumpWidget(const ProviderScope(child: JelajahApp()));
    await tester.pumpAndSettle();

    expect(find.text('Tiket Saya'), findsOneWidget);
    expect(find.text('Good Morning,'), findsNothing);
  });

  testWidgets('Home fits an Android 1080x2400 portrait viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: JelajahApp()));
    await tester.pumpAndSettle();

    expect(find.text('Good Morning,'), findsOneWidget);
    expect(find.byKey(const Key('bottom-nav-0')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
