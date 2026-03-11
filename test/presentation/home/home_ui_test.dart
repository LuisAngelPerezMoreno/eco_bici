import 'package:eco_bici/src/presentation/home/home_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HomeUI', () {
    testWidgets('muestra logo, imagen de bici y boton principal', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: HomeUI()));

      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home.logo')), findsOneWidget);
      expect(find.byKey(const Key('home.bikeImage')), findsOneWidget);
      expect(find.byKey(const Key('home.showStationsButton')), findsOneWidget);
      expect(find.text('Mostrar estaciones'), findsOneWidget);
    });

    testWidgets('ejecuta callback al tocar Mostrar estaciones', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: HomeUI(
            onShowStations: () {
              tapped = true;
            },
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home.showStationsButton')));
      await tester.pump();

      expect(tapped, isTrue);
    });
  });
}
