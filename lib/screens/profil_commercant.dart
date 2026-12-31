
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import 'reservation.dart';

class ProfilCommercantPage extends StatefulWidget {
  final int commercantId;

  const ProfilCommercantPage({
    super.key,
    required this.commercantId,
  });

  @override
  State<ProfilCommercantPage> createState() =>
      _ProfilCommercantPageState();
}

class _ProfilCommercantPageState
    extends State<ProfilCommercantPage> {
  static const vert = Color(0xFF234D37);
  static const beige = Color(0xFFFAF9F4);
  static const vertClair = Color(0xFFE8EDE4);

  Map<String, dynamic> profil = {};
  List<dynamic> aliments = [];

  bool chargement = true;
  bool reservationEffectuee = false;
  String? erreur;

  @override
  void initState() {
    super.initState();
    chargerProfil();
  }

  Future<void> chargerProfil() async {
    setState(() {
      chargement = true;
      erreur = null;
    });

    try {
      final resultat =
          await ApiService.getProfilCommercant(
        widget.commercantId,
      );

      if (!mounted) return;

      setState(() {
        profil = Map<String, dynamic>.from(
          resultat['profil'],
        );
        aliments = resultat['aliments'] as List;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erreur = e.toString()
            .replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          chargement = false;
        });
      }
    }
  }

  String information(String champ) {
    final valeur = profil[champ]?.toString() ?? '';

    return valeur.trim().isEmpty
        ? 'Non renseigné'
        : valeur;
  }

  String? urlImage(dynamic valeur) {
    if (valeur == null ||
        valeur.toString().trim().isEmpty) {
      return null;
    }

    final base = Uri.parse(ApiService.baseUrl);
    final url = base.resolve(valeur.toString());

    if (url.host == '127.0.0.1' ||
        url.host == 'localhost') {
      return url.replace(host: base.host).toString();
    }

    return url.toString();
  }

  Future<void> ouvrirLien(Uri uri) async {
    try {
      final ouvert = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!ouvert) {
        throw Exception();
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Impossible d’ouvrir cette application.',
          ),
        ),
      );
    }
  }

  String numeroWhatsApp(String numero) {
    String resultat = numero.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (resultat.startsWith('00')) {
      resultat = resultat.substring(2);
    }

    // Ajouter l'indicatif du Mali si nécessaire
    if (resultat.length == 8) {
      resultat = '223$resultat';
    }

    return resultat;
  }

  Future<void> reserver(dynamic aliment) async {
    final resultat = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ReservationPage(
          aliment: aliment,
        ),
      ),
    );

    if (!mounted) return;

    if (resultat == true) {
      reservationEffectuee = true;
      await chargerProfil();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, reservationEffectuee);
        }
      },
      child: Scaffold(
        backgroundColor: beige,
        appBar: AppBar(
          title: const Text('Profil commerçant'),
          backgroundColor: beige,
          foregroundColor: vert,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(
                context,
                reservationEffectuee,
              );
            },
          ),
        ),
        body: chargement
            ? const Center(
                child: CircularProgressIndicator(
                  color: vert,
                ),
              )
            : erreur != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            erreur!,
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: chargerProfil,
                            child: const Text('Réessayer'),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    color: vert,
                    onRefresh: chargerProfil,
                    child: ListView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      children: [
                        enteteBoutique(),
                        const SizedBox(height: 20),
                        informationsBoutique(),
                        const SizedBox(height: 20),
                        contactCommercant(),
                        const SizedBox(height: 25),
                        const Text(
                          'Aliments disponibles',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: vert,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Découvrez les aliments proposés '
                          'par cette boutique.',
                        ),
                        const SizedBox(height: 15),
                        if (aliments.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(25),
                            child: Center(
                              child: Text(
                                'Aucun aliment disponible.',
                              ),
                            ),
                          )
                        else
                          ...aliments.map(
                            (aliment) =>
                                carteAliment(aliment),
                          ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget enteteBoutique() {
    final photo = urlImage(profil['photo_boutique']);

    final nom = profil['nom_boutique']
            ?.toString()
            .trim() ??
        '';

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: vert,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              width: 95,
              height: 95,
              child: photo == null
                  ? imageBoutiqueIndisponible()
                  : Image.network(
                      photo,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          imageBoutiqueIndisponible(),
                    ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            nom.isEmpty
                ? information('responsable')
                : nom,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Commerçant FoodShare Mali',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          const Text(
            'Ensemble, donnons une seconde chance '
            'aux aliments.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget imageBoutiqueIndisponible() {
    return Container(
      color: vertClair,
      child: const Icon(
        Icons.storefront,
        size: 50,
        color: vert,
      ),
    );
  }

  Widget informationsBoutique() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'À propos de la boutique',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: vert,
            ),
          ),
          const SizedBox(height: 10),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.person_outline,
              color: vert,
            ),
            title: const Text('Responsable'),
            subtitle: Text(
              information('responsable'),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.location_on_outlined,
              color: vert,
            ),
            title: const Text('Adresse'),
            subtitle: Text(
              information('adresse'),
            ),
          ),
          const Divider(),
          const SizedBox(height: 10),
          const Text(
            'Notre boutique',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: vert,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            information('description_boutique'),
            style: const TextStyle(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget contactCommercant() {
    final autorise = profil['autoriser_contact'] == true;

    final telephone =
        profil['telephone']?.toString().trim() ?? '';

    final whatsapp =
        profil['telephone_whatsapp']
                ?.toString()
                .trim() ??
            '';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Contacter le commerçant',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: vert,
            ),
          ),
          const SizedBox(height: 12),
          if (!autorise)
            const Text(
              'Ce commerçant ne souhaite pas '
              'être contacté directement.',
            )
          else if (telephone.isEmpty && whatsapp.isEmpty)
            const Text(
              'Aucune coordonnée disponible.',
            )
          else ...[
            const Text(
              'Besoin d’informations sur un aliment '
              'ou sa récupération ?',
            ),
            const SizedBox(height: 15),
            if (telephone.isNotEmpty)
              ElevatedButton.icon(
                onPressed: () => ouvrirLien(
                  Uri(
                    scheme: 'tel',
                    path: telephone,
                  ),
                ),
                icon: const Icon(Icons.phone_outlined),
                label: const Text(
                  'Appeler le commerçant',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: vertClair,
                  foregroundColor: vert,
                  minimumSize: const Size(0, 50),
                ),
              ),
            if (whatsapp.isNotEmpty) ...[
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () => ouvrirLien(
                  Uri.https(
                    'wa.me',
                    '/${numeroWhatsApp(whatsapp)}',
                  ),
                ),
                icon: const Icon(Icons.chat_outlined),
                label: const Text(
                  'Contacter sur WhatsApp',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFF218C50),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 50),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget carteAliment(dynamic aliment) {
    final photo = urlImage(aliment['image']);
    final estDon = aliment['type_offre'] == 'don';

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 20),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 180,
            child: photo == null
                ? imageAlimentIndisponible()
                : Image.network(
                    photo,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        imageAlimentIndisponible(),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                Text(
                  aliment['nom']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: vert,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  aliment['description']
                          ?.toString() ??
                      '',
                ),
                const SizedBox(height: 12),
                Text(
                  'Quantité : ${aliment['quantite']}',
                ),
                const SizedBox(height: 6),
                Text(
                  'Récupération : '
                  '${aliment['lieu_recuperation'] ?? ''}',
                ),
                const SizedBox(height: 6),
                Text(
                  'Date limite : '
                  '${formaterDate(aliment['date_limite'])}',
                ),
                const SizedBox(height: 15),
                Text(
                  estDon
                      ? 'Gratuit'
                      : '${aliment['prix']} FCFA',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: vert,
                  ),
                ),
                const SizedBox(height: 15),
                ElevatedButton.icon(
                  onPressed: () => reserver(aliment),
                  icon: const Icon(
                    Icons.shopping_basket_outlined,
                  ),
                  label: const Text(
                    'Réserver cet aliment',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: vert,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 50),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String formaterDate(dynamic valeur) {
    final date = DateTime.tryParse(
      valeur?.toString() ?? '',
    )?.toLocal();

    if (date == null) return 'Non renseignée';

    return '${date.day}/${date.month}/${date.year} '
        'à ${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  Widget imageAlimentIndisponible() {
    return Container(
      color: vertClair,
      child: const Icon(
        Icons.restaurant,
        color: vert,
        size: 55,
      ),
    );
  }
}
