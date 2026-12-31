import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'espace_client.dart';
import 'espace_commercant.dart';

class ConnexionPage extends StatefulWidget {
  const ConnexionPage({super.key});

  @override
  State<ConnexionPage> createState() => _ConnexionPageState();
}

class _ConnexionPageState extends State<ConnexionPage> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _masquerMotDePasse = true;
  bool _chargement = false;

 Future<void> seConnecter() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() {
    _chargement = true;
  });

  try {
    final resultat = await ApiService.connexion(
      _usernameController.text.trim(),
      _passwordController.text,
    );

    final utilisateur = resultat['utilisateur'];
    final String username = utilisateur['username'];
    final String type = utilisateur['type_utilisateur'];

    if (type != 'client' && type != 'commercant') {
      throw Exception('Type de compte non autorisé.');
    }

    // Enregistrer les jetons JWT
    await StorageService.enregistrerSession(resultat);

    if (!mounted) return;

    // Redirection selon le type de compte
    if (type == 'client') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => EspaceClientPage(
            username: username,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => EspaceCommercantPage(
            username: username,
          ),
        ),
      );
    }

  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        content: Text(
          e.toString().replaceFirst('Exception: ', ''),
        ),
      ),
    );

  } finally {
    if (mounted) {
      setState(() {
        _chargement = false;
      });
    }
  }
}

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const vert = Color(0xFF16804A);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF6),

      appBar: AppBar(
        title: const Text('Connexion'),
        backgroundColor: const Color(0xFFF7FAF6),
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),

            child: Form(
              key: _formKey,

              child: Column(
                children: [
                  const Icon(
                    Icons.eco,
                    size: 80,
                    color: vert,
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'FoodShare Mali',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: vert,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Bienvenue !',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Connectez-vous à votre compte',
                    style: TextStyle(
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 35),

                  // Nom d'utilisateur
                  TextFormField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      labelText: "Nom d'utilisateur",
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: vert,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return "Saisissez votre nom d'utilisateur";
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  // Mot de passe
                 TextFormField(
  controller: _passwordController,
  obscureText: _masquerMotDePasse,
  keyboardType: TextInputType.visiblePassword,
  autocorrect: false,
  enableSuggestions: false,

                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: vert,
                      ),

                      suffixIcon: IconButton(
                        icon: Icon(
                          _masquerMotDePasse
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            _masquerMotDePasse =
                                !_masquerMotDePasse;
                          });
                        },
                      ),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Saisissez votre mot de passe';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 25),

                  // Bouton de connexion
                  SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton(
                      onPressed: _chargement
                          ? null
                          : seConnecter,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: vert,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),

                      child: _chargement
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              'Se connecter',
                              style: TextStyle(fontSize: 17),
                            ),
                    ),
                  ),

                  const SizedBox(height: 35),

                  const Text(
                    'Chaque aliment sauvé compte 💚',
                    style: TextStyle(color: vert),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}