import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'connexion.dart';

class InscriptionPage extends StatefulWidget {
  const InscriptionPage({super.key});

  @override
  State<InscriptionPage> createState() =>
      _InscriptionPageState();
}

class _InscriptionPageState extends State<InscriptionPage> {
  static const vert = Color(0xFF234D37);
  static const beige = Color(0xFFFAF9F4);
  static const vertClair = Color(0xFFE8EDE4);

  final _formKey = GlobalKey<FormState>();

  final username = TextEditingController();
  final email = TextEditingController();
  final telephone = TextEditingController();
  final password1 = TextEditingController();
  final password2 = TextEditingController();

  String typeUtilisateur = 'client';

  bool chargement = false;
  bool masquer1 = true;
  bool masquer2 = true;

  @override
  void dispose() {
    username.dispose();
    email.dispose();
    telephone.dispose();
    password1.dispose();
    password2.dispose();
    super.dispose();
  }

  Future<void> inscrire() async {
    if (chargement) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => chargement = true);

    try {
      await ApiService.inscription(
        username: username.text.trim(),
        email: email.text.trim(),
        telephone: telephone.text.trim(),
        typeUtilisateur: typeUtilisateur,
        password1: password1.text,
        password2: password2.text,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: vert,
            size: 65,
          ),
          title: const Text('Bienvenue !'),
          content: const Text(
            'Votre compte FoodShare Mali a été '
            'créé avec succès. Vous pouvez '
            'maintenant vous connecter.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Se connecter'),
            ),
          ],
        ),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ConnexionPage(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => chargement = false);
      }
    }
  }

  Widget choixCompte(
    String valeur,
    String titre,
    String description,
    IconData icone,
  ) {
    final selectionne = typeUtilisateur == valeur;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: chargement
            ? null
            : () {
                setState(() {
                  typeUtilisateur = valeur;
                });
              },
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: selectionne
                ? vertClair
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selectionne
                  ? vert
                  : Colors.grey.shade300,
              width: selectionne ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icone, color: vert, size: 32),
              const SizedBox(height: 10),
              Text(
                titre,
                style: const TextStyle(
                  color: vert,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
              Icon(
                selectionne
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: selectionne
                    ? vert
                    : Colors.grey,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget champ({
    required TextEditingController controller,
    required String titre,
    required IconData icone,
    bool secret = false,
    Widget? suffixe,
    TextInputType clavier = TextInputType.text,
    String? Function(String?)? validation,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        enabled: !chargement,
        obscureText: secret,
        keyboardType: clavier,
        validator: validation,
        decoration: InputDecoration(
          labelText: titre,
          prefixIcon: Icon(icone, color: vert),
          suffixIcon: suffixe,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(17),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: Colors.grey.shade300,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: Colors.grey.shade300,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: vert,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        foregroundColor: vert,
        title: const Text('FoodShare Mali'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 38,
                  backgroundColor: vertClair,
                  child: Icon(
                    Icons.eco,
                    color: vert,
                    size: 45,
                  ),
                ),

                const SizedBox(height: 15),

                const Text(
                  'Créer un compte',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: vert,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Rejoignez la communauté FoodShare Mali',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 25),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Choisissez votre type de compte',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: vert,
                      fontSize: 16,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    choixCompte(
                      'client',
                      'Client',
                      'Découvrir et réserver des aliments',
                      Icons.person_outline,
                    ),
                    const SizedBox(width: 12),
                    choixCompte(
                      'commercant',
                      'Commerçant',
                      'Publier et partager des aliments',
                      Icons.storefront_outlined,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                champ(
                  controller: username,
                  titre: "Nom d'utilisateur",
                  icone: Icons.person_outline,
                  validation: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return "Saisissez un nom d'utilisateur";
                    }
                    return null;
                  },
                ),

                champ(
                  controller: email,
                  titre: 'Adresse e-mail',
                  icone: Icons.email_outlined,
                  clavier: TextInputType.emailAddress,
                  validation: (v) {
                    if (v == null ||
                        !v.contains('@') ||
                        !v.contains('.')) {
                      return 'Adresse e-mail invalide';
                    }
                    return null;
                  },
                ),

                champ(
                  controller: telephone,
                  titre: 'Téléphone (facultatif)',
                  icone: Icons.phone_outlined,
                  clavier: TextInputType.phone,
                ),

                champ(
                  controller: password1,
                  titre: 'Mot de passe',
                  icone: Icons.lock_outline,
                  secret: masquer1,
                  suffixe: IconButton(
                    icon: Icon(
                      masquer1
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () {
                      setState(() {
                        masquer1 = !masquer1;
                      });
                    },
                  ),
                  validation: (v) {
                    if (v == null || v.length < 8) {
                      return 'Au moins 8 caractères';
                    }
                    return null;
                  },
                ),

                champ(
                  controller: password2,
                  titre: 'Confirmer le mot de passe',
                  icone: Icons.lock_outline,
                  secret: masquer2,
                  suffixe: IconButton(
                    icon: Icon(
                      masquer2
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () {
                      setState(() {
                        masquer2 = !masquer2;
                      });
                    },
                  ),
                  validation: (v) {
                    if (v != password1.text) {
                      return 'Les mots de passe sont différents';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 53,
                  child: ElevatedButton(
                    onPressed: chargement ? null : inscrire,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: vert,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: chargement
                        ? const SizedBox(
                            width: 23,
                            height: 23,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Créer mon compte',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 15),

                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.center,
                  children: [
                    const Text('Déjà un compte ?'),
                    TextButton(
                      onPressed: chargement
                          ? null
                          : () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ConnexionPage(),
                                ),
                              );
                            },
                      child: const Text(
                        'Se connecter',
                        style: TextStyle(
                          color: vert,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                const Text(
                  '🌱 Chaque aliment sauvé compte !',
                  style: TextStyle(color: vert),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
