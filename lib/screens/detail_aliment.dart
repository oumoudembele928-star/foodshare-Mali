
import 'package:flutter/material.dart';
import 'reservation.dart';
import 'profil_commercant.dart';
import '../services/api_service.dart';

class DetailAlimentPage extends StatelessWidget {
  final dynamic aliment;
  final String? imageUrl;

  const DetailAlimentPage({
    super.key,
    required this.aliment,
    required this.imageUrl,
  });

  static const vert = Color(0xFF234D37);
  static const beige = Color(0xFFFAF9F4);

  String information(String champ) {
    final valeur = aliment[champ]?.toString() ?? '';
    return valeur.trim().isEmpty
        ? 'Non renseigné'
        : valeur;
  }

  String dateLimite() {
    final date = DateTime.tryParse(
      information('date_limite'),
    )?.toLocal();

    if (date == null) return 'Non renseignée';

    return '${date.day}/${date.month}/${date.year} '
        'à ${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> voirCommercant(
    BuildContext context,
  ) async {
    final commercantId = int.tryParse(
      aliment['commercant_id'].toString(),
    );

    if (commercantId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profil commerçant indisponible.',
          ),
        ),
      );
      return;
    }

    final resultat = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilCommercantPage(
          commercantId: commercantId,
        ),
      ),
    );

    if (!context.mounted) return;

    if (resultat == true) {
      Navigator.pop(context, true);
    }
  }
// ==========================================
// FORMULAIRE DE SIGNALEMENT
// ==========================================

Future<void> signalerAliment(BuildContext context) async {
  String motif = 'aliment_abime';
  String description = '';
  bool envoiEnCours = false;

  final motifs = {
    'aliment_abime': 'Aliment abîmé ou suspect',
    'description': 'Description trompeuse',
    'prix': 'Problème de prix',
    'comportement': 'Comportement du commerçant',
    'autre': 'Autre problème',
  };

  final resultat = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return PopScope(
            canPop: !envoiEnCours,
            child: AlertDialog(
              backgroundColor: beige,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),

              icon: const Icon(
                Icons.flag_outlined,
                color: Color(0xFFC62828),
                size: 40,
              ),

              title: const Text(
                'Signaler un problème',
                style: TextStyle(
                  color: Color(0xFFC62828),
                  fontWeight: FontWeight.bold,
                ),
              ),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pourquoi souhaitez-vous signaler cet aliment ?',
                    ),

                    const SizedBox(height: 20),

                    // Choix du motif
                    DropdownButtonFormField<String>(
                      initialValue: motif,
                      isExpanded: true,

                      decoration: const InputDecoration(
                        labelText: 'Motif du signalement',
                        border: OutlineInputBorder(),
                      ),

                      items: motifs.entries.map((element) {
                        return DropdownMenuItem<String>(
                          value: element.key,
                          child: Text(
                            element.value,
                            style: const TextStyle(fontSize: 13),
                          ),
                        );
                      }).toList(),

                      onChanged: envoiEnCours
                          ? null
                          : (valeur) {
                              if (valeur != null) {
                                setState(() {
                                  motif = valeur;
                                });
                              }
                            },
                    ),

                    const SizedBox(height: 20),

                    // Description facultative
                    TextFormField(
                      enabled: !envoiEnCours,
                      maxLines: 4,

                      onChanged: (valeur) {
                        description = valeur;
                      },

                      decoration: const InputDecoration(
                        labelText: 'Description (facultative)',
                        hintText: 'Décrivez le problème rencontré...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),

              actions: [
                // Annuler
                TextButton(
                  onPressed: envoiEnCours
                      ? null
                      : () {
                          Navigator.pop(dialogContext, false);
                        },
                  child: const Text(
                    'Annuler',
                    style: TextStyle(color: vert),
                  ),
                ),

                // Envoyer le signalement
                ElevatedButton(
                  onPressed: envoiEnCours
                      ? null
                      : () async {
                          setState(() {
                            envoiEnCours = true;
                          });

                          try {
                            await ApiService.signalerAliment(
                              alimentId: int.parse(
                                aliment['id'].toString(),
                              ),
                              motif: motif,
                              description: description,
                            );

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext, true);

                          } catch (e) {
                            if (!dialogContext.mounted) return;

                            setState(() {
                              envoiEnCours = false;
                            });

                            ScaffoldMessenger.of(dialogContext)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceFirst(
                                    'Exception: ',
                                    '',
                                  ),
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC62828),
                    foregroundColor: Colors.white,
                  ),

                  child: envoiEnCours
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Envoyer'),
                ),
              ],
            ),
          );
        },
      );
    },
  );

  // Confirmation du signalement
  if (!context.mounted) return;

  if (resultat == true) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Votre signalement a été envoyé avec succès.',
        ),
        backgroundColor: vert,
      ),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    final estDon = aliment['type_offre'] == 'don';

    return Scaffold(
      backgroundColor: beige,

      appBar: AppBar(
        title: const Text("Détails de l'aliment"),
        backgroundColor: beige,
        foregroundColor: vert,
        elevation: 0,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Photo
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 240,
              width: double.infinity,
              child: imageUrl == null
                  ? imageIndisponible()
                  : Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) {
                        return imageIndisponible();
                      },
                    ),
            ),
          ),

          const SizedBox(height: 20),

          // Type d'offre
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              label: Text(
                estDon ? 'Don gratuit' : 'Vente',
              ),
              backgroundColor:
                  const Color(0xFFE8EDE4),
            ),
          ),

          const SizedBox(height: 10),

          // Nom
          Text(
            information('nom'),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: vert,
            ),
          ),

          const SizedBox(height: 10),

          // Prix
          Text(
            estDon
                ? 'Gratuit'
                : '${information('prix')} FCFA',
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: vert,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Description',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: vert,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            information('description'),
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Informations sur cet aliment',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: vert,
            ),
          ),

          const SizedBox(height: 15),

          carteInformation(
            Icons.inventory_2_outlined,
            'Quantité disponible',
            information('quantite'),
          ),

          carteInformation(
            Icons.calendar_month_outlined,
            'Date limite',
            dateLimite(),
          ),

          carteInformation(
            Icons.ac_unit,
            'Conditions de conservation',
            information('conditions_conservation'),
          ),

          carteInformation(
            Icons.warning_amber_rounded,
            'Allergènes',
            information('allergenes'),
          ),

          carteInformation(
            Icons.location_on_outlined,
            'Lieu de récupération',
            information('lieu_recuperation'),
          ),

          const SizedBox(height: 20),

          const Text(
            'Le commerçant',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: vert,
            ),
          ),

          const SizedBox(height: 15),

          carteInformation(
            Icons.storefront,
            'Publié par',
            information('nom_commercant'),
          ),

          // Nouveau bouton : Voir le commerçant
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => voirCommercant(context),
              icon: const Icon(
                Icons.person_outline,
              ),
              label: const Text(
                'Voir le commerçant',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFFE8EDE4),
                foregroundColor: vert,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(15),
                ),
              ),
            ),
          ),

                   const SizedBox(height: 15),

          // Bouton de signalement
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => signalerAliment(context),

              icon: const Icon(
                Icons.flag_outlined,
              ),

              label: const Text(
                'Signaler un problème',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFC62828),
                backgroundColor: const Color(0xFFFFF1F0),

                side: const BorderSide(
                  color: Color(0xFFC62828),
                ),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),

      // Bouton de réservation
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: () async {
                final reservationEffectuee =
                    await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ReservationPage(
                      aliment: aliment,
                    ),
                  ),
                );

                if (!context.mounted) return;

                if (reservationEffectuee == true) {
                  Navigator.pop(context, true);
                }
              },
              icon: const Icon(
                Icons.shopping_basket_outlined,
              ),
              label: const Text(
                'Réserver cet aliment',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: vert,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget imageIndisponible() {
    return Container(
      color: const Color(0xFFE8EDE4),
      child: const Icon(
        Icons.restaurant,
        size: 65,
        color: vert,
      ),
    );
  }

  Widget carteInformation(
    IconData icone,
    String titre,
    String valeur,
  ) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icone, color: vert),
        title: Text(
          titre,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: vert,
          ),
        ),
        subtitle: Text(valeur),
      ),
    );
  }
}
