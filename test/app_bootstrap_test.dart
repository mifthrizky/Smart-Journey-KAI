import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/bootstrap.dart';
import 'package:jelajah_nusantara/features/puzzle_jalur/data/rail_rush_progress_store.dart';
import 'package:jelajah_nusantara/features/puzzle_jalur/domain/rail_rush_progress.dart';
import 'package:jelajah_nusantara/shared/state/demo_persistence.dart';

void main() {
  BootstrapResult result() => BootstrapResult(
    railRushStore: RailRushProgressStore(),
    demoStore: MemoryDemoProgressStore(),
    railRushProgress: const RailRushProgress(),
    demoProgress: null,
  );

  testWidgets('startup loader is visible until bootstrap completes', (
    tester,
  ) async {
    final completer = Completer<BootstrapResult>();
    await tester.pumpWidget(
      JelajahBootstrap(
        bootstrapLoader: () => completer.future,
        warmAssets: false,
      ),
    );

    expect(find.byKey(const Key('startup-departure-scene')), findsOneWidget);
    expect(find.text('Menyiapkan perjalananmu'), findsOneWidget);
    expect(find.text('Good Morning,'), findsNothing);

    completer.complete(result());
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Good Morning,'), findsOneWidget);
    expect(find.byKey(const Key('startup-departure-scene')), findsNothing);
  });

  testWidgets('bootstrap preserves a cold-start deep link', (tester) async {
    await tester.pumpWidget(
      JelajahBootstrap(
        initialLocation: '/tickets',
        bootstrapLoader: () async => result(),
        warmAssets: false,
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Tiket Saya'), findsOneWidget);
    expect(find.text('Good Morning,'), findsNothing);
  });

  testWidgets('recording mode preserves the complete loading timeline', (
    tester,
  ) async {
    await tester.pumpWidget(
      JelajahBootstrap(
        recordingMode: true,
        bootstrapLoader: () async => result(),
        warmAssets: false,
      ),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byKey(const Key('startup-departure-scene')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 260));
    expect(find.text('Good Morning,'), findsOneWidget);
  });

  testWidgets('reduced motion skips the recording delay', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: JelajahBootstrap(
          recordingMode: true,
          bootstrapLoader: () async => result(),
          warmAssets: false,
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Good Morning,'), findsOneWidget);
  });

  testWidgets('bootstrap failure falls back to safe local defaults', (
    tester,
  ) async {
    await tester.pumpWidget(
      JelajahBootstrap(
        bootstrapLoader: () =>
            Future<BootstrapResult>.error(StateError('broken local snapshot')),
        warmAssets: false,
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Good Morning,'), findsOneWidget);
    expect(find.text('427 / 500 KM'), findsOneWidget);
  });

  testWidgets('iPhone 16 loader uses cinematic hero geometry', (tester) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final completer = Completer<BootstrapResult>();
    await tester.pumpWidget(
      JelajahBootstrap(
        bootstrapLoader: () => completer.future,
        warmAssets: false,
      ),
    );
    await tester.pump();

    final sceneSize = tester.getSize(
      find.byKey(const Key('startup-departure-scene')),
    );
    final trainSize = tester.getSize(
      find.byKey(const Key('startup-train-hero')),
    );
    final statusSize = tester.getSize(
      find.byKey(const Key('startup-status-rail')),
    );
    final markSize = tester.getSize(
      find.byKey(const Key('startup-brand-mark')),
    );

    expect(sceneSize.height, greaterThanOrEqualTo(280));
    expect(trainSize.width, inInclusiveRange(260, 292));
    expect(statusSize.width, greaterThanOrEqualTo(340));
    expect(markSize, const Size(62, 62));
    expect(find.byKey(const Key('startup-train-fallback')), findsOneWidget);
    expect(tester.takeException(), isNull);

    completer.complete(result());
    await tester.pump();
    await tester.pumpAndSettle();
  });

  test('Web boot shell uses fluid cinematic sizing and the shared train', () {
    final html = File('web/index.html').readAsStringSync();

    expect(
      html,
      contains(
        'name="viewport" content="width=device-width, initial-scale=1.0"',
      ),
    );
    expect(html, contains('width: min(90vw, 860px)'));
    expect(html, contains('@media (max-width: 520px)'));
    expect(html, contains('width: clamp(260px, 72vw, 292px)'));
    expect(html, contains('font-size: clamp(32px, 7vw, 72px)'));
    expect(html, contains('width: clamp(250px, 70vw, 680px)'));
    expect(
      html,
      contains('assets/assets/images/loading/jelajah_loading_train.webp'),
    );
    expect(html, isNot(contains('width: min(78vw, 330px)')));
  });

  for (final size in const [
    Size(360, 800),
    Size(390, 844),
    Size(393, 852),
    Size(430, 932),
  ]) {
    testWidgets(
      'startup loader fits ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final completer = Completer<BootstrapResult>();
        await tester.pumpWidget(
          JelajahBootstrap(
            bootstrapLoader: () => completer.future,
            warmAssets: false,
          ),
        );
        await tester.pump();

        expect(
          find.byKey(const Key('startup-departure-scene')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        completer.complete(result());
        await tester.pump();
        await tester.pumpAndSettle();
      },
    );
  }
}
