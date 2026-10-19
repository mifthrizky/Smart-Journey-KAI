import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';

void main() {
  testWidgets('selected Home artwork is bundled', (tester) async {
    final header = await rootBundle.load(
      'assets/images/home/home_header_scene.png',
    );
    final banner = await rootBundle.load(
      'assets/images/home/jelajah_promo_train.png',
    );

    expect(header.lengthInBytes, greaterThan(100000));
    expect(banner.lengthInBytes, greaterThan(100000));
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
                    'assets/images/home/home_header_scene.png',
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
                    'assets/images/home/jelajah_promo_train.png',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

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
}
