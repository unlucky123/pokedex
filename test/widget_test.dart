import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/main.dart';

void main() {
  testWidgets('shows the Pokedex home screen', (tester) async {
    await tester.pumpWidget(const PokedexApp());

    expect(find.text('Pokedex'), findsOneWidget);
  });
}
