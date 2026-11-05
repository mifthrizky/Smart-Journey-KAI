import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/core/theme/app_colors.dart';
import 'package:jelajah_nusantara/shared/widgets/contextual_loko_launcher.dart';

void main() {
  testWidgets('expanded contextual labels fit at 360 logical pixels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final item in const [
      ('Tanya Loko', 176.0),
      ('Tanya tiketmu', 196.0),
      ('Bantu perjalanan', 220.0),
      ('Cari misi', 164.0),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            floatingActionButton: ContextualLokoLauncher(
              label: item.$1,
              minimumExpandedWidth: item.$2,
              onPressed: _noop,
            ),
          ),
        ),
      );
      await tester.pump();
      final paragraph = tester.renderObject<RenderParagraph>(
        find.byKey(const Key('contextual-loko-label')),
      );
      expect(paragraph.didExceedMaxLines, isFalse, reason: item.$1);
      final width = tester
          .getSize(find.byKey(const Key('contextual-loko-surface')))
          .width;
      expect(width, greaterThanOrEqualTo(item.$2));
      expect(width, lessThanOrEqualTo(220));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'Loko appears on lifecycle pages and opens contextual assistant',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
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
      await tester.pump();
      expect(find.byKey(const Key('contextual-loko-launcher')), findsOneWidget);

      router.go(AppRoutes.ticketsPath);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('contextual-loko-launcher')), findsOneWidget);
      await tester.tap(find.byKey(const Key('contextual-loko-launcher')));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.assistantPath);
      expect(router.state.uri.queryParameters['source'], 'tickets');
      expect(find.text('Fasilitas'), findsOneWidget);
      expect(find.text('Reminder'), findsOneWidget);
      expect(find.text('E-ticket'), findsOneWidget);
      expect(find.byKey(const Key('contextual-loko-launcher')), findsNothing);
      final ticketNavIcon = tester.widget<Icon>(
        find
            .descendant(
              of: find.byKey(const Key('bottom-nav-2')),
              matching: find.byType(Icon),
            )
            .first,
      );
      expect(ticketNavIcon.color, AppColors.kaiBlue);

      router.go(AppRoutes.assistantLocation('jelajah'));
      await tester.pumpAndSettle();
      final jelajahNavIcon = tester.widget<Icon>(
        find
            .descendant(
              of: find.byKey(const Key('bottom-nav-3')),
              matching: find.byType(Icon),
            )
            .first,
      );
      expect(jelajahNavIcon.color, AppColors.kaiBlue);
      expect(tester.takeException(), isNull);
    },
  );
}

void _noop() {}
