import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jelajah_nusantara/app/app.dart';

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
    expect(find.text('My Tickets'), findsOneWidget);
    expect(find.text('Jelajah'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);

    await tester.tap(find.text('Jelajah'));
    await tester.pumpAndSettle();

    expect(find.text('Every kilometre tells a story'), findsOneWidget);
    expect(find.text('427 / 500 KM'), findsOneWidget);
  });
}
