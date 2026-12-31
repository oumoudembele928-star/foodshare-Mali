
import 'package:flutter/material.dart';
import 'screens/connexion.dart';
import 'screens/inscription.dart';
void main() {
  runApp(const FoodShareMali());
}

class FoodShareMali extends StatelessWidget {
  const FoodShareMali({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FoodShare Mali',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF16804A),
        ),
        useMaterial3: true,
      ),
      home: const AccueilPage(),
    );
  }
}

class AccueilPage extends StatelessWidget {
  const AccueilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          '🌿 FoodShare Mali',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF174B32),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.eco,
                  size: 95,
                  color: Color(0xFF16804A),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Ensemble, réduisons le '
                  'gaspillage alimentaire au Mali !',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF174B32),
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Donnez une seconde vie aux aliments. '
                  'Découvrez des dons et des offres '
                  'à prix réduits près de chez vous.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 35),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const ConnexionPage(),
    ),
  );
},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16804A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(17),
                    ),
                    child: const Text('Se connecter'),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const InscriptionPage(),
    ),
  );
},
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(17),
                    ),
                    child: const Text("Créer un compte"),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  '🌱 Chaque aliment sauvé compte !',
                  style: TextStyle(
                    color: Color(0xFF16804A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
