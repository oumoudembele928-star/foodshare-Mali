import 'package:flutter_test/flutter_test.dart';
import 'package:foodshare_mali/main.dart';

void main() {
  testWidgets(
    'Vérification de la page d’accueil de FoodShare Mali',
    (WidgetTester tester) async {

      // Lancer l'application
      await tester.pumpWidget(const FoodShareMali());

      // Vérifier le nom de l'application
      expect(
        find.textContaining('FoodShare Mali'),
        findsWidgets,
      );

      // Vérifier le bouton de connexion
      expect(
        find.text('Se connecter'),
        findsOneWidget,
      );

      // Vérifier le bouton d'inscription
      expect(
        find.text('Créer un compte'),
        findsOneWidget,
      );
    },
  );
}