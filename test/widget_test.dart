import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:endroits_favoris/main.dart';

void main() {
  testWidgets('L’application affiche son écran principal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MonApplication()));

    expect(find.text('Mes endroits préférés'), findsOneWidget);
  });
}
