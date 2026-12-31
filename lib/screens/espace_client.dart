import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import 'detail_aliment.dart';

class EspaceClientPage extends StatefulWidget {
  final String username;

  const EspaceClientPage({
    super.key,
    required this.username,
  });

  @override
  State<EspaceClientPage> createState() =>
      _EspaceClientPageState();
}

class _EspaceClientPageState
    extends State<EspaceClientPage> {

  static const vert = Color(0xFF234D37);
  static const beige = Color(0xFFFAF9F4);
  static const vertClair = Color(0xFFE8EDE4);

  int _index = 0;
  String _filtre = 'Tout';
  List<dynamic> _aliments = [];
  bool _chargement = true;
  String? _erreur;
  String _recherche = '';
  List<dynamic> _reservations = [];
  bool _chargementReservations = true;
  String? _erreurReservations;
  String _filtreReservation = 'toutes';

  static const statuts = <String, String>{
    'toutes': 'Toutes',
    'en_attente': 'En attente',
    'confirmee': 'Confirmée',
    'refusee': 'Refusée',
    'annulee': 'Annulée',
    'recuperee': 'Récupérée',
  };

  Future<void> chargerReservations() async {
    if (!mounted) return;
    setState(() {
      _chargementReservations = true;
      _erreurReservations = null;
    });
    try {
      final reservations = await ApiService.getMesReservations();
      if (!mounted) return;
      setState(() {
        _reservations = reservations;
        _chargementReservations = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erreurReservations = e.toString().replaceFirst('Exception: ', '');
        _chargementReservations = false;
      });
    }
  }


  @override
  void initState() {
    super.initState();
    chargerAliments();
  }

  Future<void> chargerAliments() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });
    try {
      final aliments = await ApiService.getAliments();
      if (!mounted) return;
      setState(() {
        _aliments = aliments;
        _chargement = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erreur = 'Impossible de charger les aliments. Vérifiez la connexion au serveur.';
        _chargement = false;
      });
    }
  }

  List<dynamic> get alimentsFiltres => _aliments.where((aliment) {
    final nom = (aliment['nom'] ?? '').toString().toLowerCase();
    final type = aliment['type_offre'];
    return nom.contains(_recherche.trim().toLowerCase()) &&
        (_filtre == 'Tout' ||
         (_filtre == 'Dons' && type == 'don') ||
         (_filtre == 'Ventes' && type == 'vente'));
  }).toList();

  // Déconnexion
  Future<void> deconnexion() async {
    await StorageService.deconnexion();

    if (!mounted) return;

    Navigator.popUntil(
      context,
      (route) => route.isFirst,
    );
  }

  void changerPage(int index) {
    setState(() {
      _index = index;
    });
    if (index == 1) chargerReservations();
    if (index == 0) chargerAliments();
  }


  // Structure principale
  @override
  Widget build(BuildContext context) {
    final pages = [
      pageAccueil(),
      pageReservations(),
      pageProfil(),
    ];

    return Scaffold(
      backgroundColor: beige,

      appBar: AppBar(
        backgroundColor: beige,
        foregroundColor: vert,
        elevation: 0,
        centerTitle: true,

        title: const Text(
          'FoodShare Mali',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => changerPage(2),
          ),
        ],
      ),

      // Menu latéral
      drawer: Drawer(
        backgroundColor: beige,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: vert,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.eco,
                    size: 45,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.username,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Espace client',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            ListTile(
  leading: const Icon(Icons.info_outline),
  title: const Text('À propos de FoodShare Mali'),
  onTap: () {
    Navigator.pop(context);
    afficherInformation(
      'À propos de FoodShare Mali',
      Icons.eco,
      'FoodShare Mali est une application de lutte '
      'contre le gaspillage alimentaire au Mali.\n\n'
      'Elle permet aux commerçants de proposer '
      'leurs surplus alimentaires gratuitement '
      'ou à prix réduits.\n\n'
      '🌱 Chaque aliment sauvé compte !',
    );
  },
),

ListTile(
  leading: const Icon(Icons.help_outline),
  title: const Text('Aide et assistance'),
  onTap: () {
    Navigator.pop(context);
    afficherInformation(
      'Aide et assistance',
      Icons.help_outline,
      'Comment utiliser FoodShare Mali ?\n\n'
      '1. Consultez les aliments disponibles.\n\n'
      '2. Choisissez un aliment et réservez '
      'la quantité souhaitée.\n\n'
      '3. Attendez la confirmation du commerçant.\n\n'
      '4. Récupérez votre aliment au lieu indiqué.\n\n'
      'Vous pouvez contacter le commerçant si '
      'ses coordonnées sont accessibles.',
    );
  },
),

ListTile(
  leading: const Icon(Icons.description_outlined),
  title: const Text("Conditions d'utilisation"),
  onTap: () {
    Navigator.pop(context);
    afficherInformation(
      "Conditions d'utilisation",
      Icons.description_outlined,
      'Les utilisateurs doivent respecter '
      'les règles suivantes :\n\n'
      '• Fournir des informations exactes.\n\n'
      '• Respecter les réservations effectuées.\n\n'
      '• Respecter les dates limites de consommation.\n\n'
      '• Adopter un comportement respectueux '
      'envers les autres utilisateurs.',
    );
  },
),

ListTile(
  leading: const Icon(Icons.privacy_tip_outlined),
  title: const Text('Politique de confidentialité'),
  onTap: () {
    Navigator.pop(context);
    afficherInformation(
      'Politique de confidentialité',
      Icons.privacy_tip_outlined,
      'FoodShare Mali utilise les informations '
      'du compte pour permettre la connexion '
      'et la gestion des réservations.\n\n'
      'Les coordonnées des commerçants sont '
      'affichées selon leur autorisation.\n\n'
      'Ne communiquez jamais votre mot de passe '
      'à un autre utilisateur.',
    );
  },
),

            const Divider(),

            ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.red,
              ),
              title: const Text(
                'Se déconnecter',
                style: TextStyle(color: Colors.red),
              ),
              onTap: deconnexion,
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: pages[_index],
      ),

      // Menu inférieur
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: changerPage,
        backgroundColor: Colors.white,
        selectedItemColor: vert,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Réservations',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // PAGE D'ACCUEIL CLIENT
  Widget pageAccueil() {
    return RefreshIndicator(
      color: vert,
      onRefresh: chargerAliments,
      child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Bonjour ${widget.username} ! 👋',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: vert,
          ),
        ),

        const SizedBox(height: 5),

        const Text(
          'Consommons autrement.',
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 22),

        // Bannière
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: vert,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.eco_outlined,
                color: Colors.white,
                size: 45,
              ),

              SizedBox(height: 15),

              Text(
                'Donnons une seconde chance aux aliments.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 10),

              Text(
                'Chaque aliment sauvé fait la différence.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        // Barre de recherche
        TextField(
          onChanged: (valeur) {
            setState(() => _recherche = valeur);
          },
          decoration: InputDecoration(
            hintText: 'Rechercher un aliment...',
            prefixIcon: const Icon(
              Icons.search,
              color: vert,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        const SizedBox(height: 25),

        const Text(
          'Explorer les aliments',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: vert,
          ),
        ),

        const SizedBox(height: 15),

        // Filtres
        Row(
          children: [
            boutonFiltre('Tout'),
            const SizedBox(width: 10),
            boutonFiltre('Dons'),
            const SizedBox(width: 10),
            boutonFiltre('Ventes'),
          ],
        ),

        const SizedBox(height: 25),

        if (_chargement)
          const Center(child: CircularProgressIndicator(color: vert))
        else if (_erreur != null)
          Column(
            children: [
              Text(_erreur!, textAlign: TextAlign.center),
              TextButton(onPressed: chargerAliments, child: const Text('Réessayer')),
            ],
          )
        else if (alimentsFiltres.isEmpty)
          const Center(child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Aucun aliment disponible pour cette recherche.'),
          ))
        else
          ...alimentsFiltres.map((aliment) => carteAliment(aliment)),
      ],
      ),
    );
  }

  String? urlImage(dynamic image) {
    if (image == null || image.toString().isEmpty) return null;
    final base = Uri.parse(ApiService.baseUrl);
    final uri = base.resolve(image.toString());
    if (uri.host == '127.0.0.1' || uri.host == 'localhost') {
      return uri.replace(host: base.host).toString();
    }
    return uri.toString();
  }

  Widget carteAliment(dynamic aliment) {
    final image = urlImage(aliment['image']);
    final prix = aliment['type_offre'] == 'don'
        ? 'Gratuit' : "${aliment['prix'] ?? 'Non renseigné'} FCFA";
    const placeholder = ColoredBox(
      color: vertClair,
      child: Center(child: Icon(Icons.restaurant, color: vert, size: 32)),
    );
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 90, height: 100,
                child: image == null ? placeholder : Image.network(
                  image, fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => placeholder,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text((aliment['nom'] ?? '').toString(),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: vert)),
                const SizedBox(height: 5),
                Text(prix, style: const TextStyle(color: vert, fontWeight: FontWeight.bold)),
                Text("Quantité : ${aliment['quantite']}"),
                Text((aliment['lieu_recuperation'] ?? '').toString(),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                TextButton(
      onPressed: () async {
  final reservationEffectuee = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (context) => DetailAlimentPage(
        aliment: aliment,
        imageUrl: urlImage(aliment['image']),
      ),
    ),
  );

  if (!mounted) return;

  if (reservationEffectuee == true) {
    chargerAliments();
  }
},
                  child: const Text('Voir les détails'),
                ),
              ],
            )),
          ],
        ),
      ),
    );
  }

  // Boutons de filtre
  Widget boutonFiltre(String titre) {
    final selectionne = _filtre == titre;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _filtre = titre;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selectionne ? vert : vertClair,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            titre,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selectionne ? Colors.white : vert,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // PAGE DES RÉSERVATIONS
  Widget pageReservations() {
    final reservations = _reservations.where((r) =>
        _filtreReservation == 'toutes' ||
        r['statut'] == _filtreReservation).toList();

    return RefreshIndicator(
      color: vert,
      onRefresh: chargerReservations,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Mes réservations', style: TextStyle(
            fontSize: 26, fontWeight: FontWeight.bold, color: vert)),
          const SizedBox(height: 8),
          const Text('Retrouvez et suivez vos réservations.',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: statuts.entries.map((entry) => ChoiceChip(
              label: Text(entry.value),
              selected: _filtreReservation == entry.key,
              selectedColor: vert,
              backgroundColor: vertClair,
              showCheckmark: false,
              labelStyle: TextStyle(color: _filtreReservation == entry.key
                  ? Colors.white : vert),
              onSelected: (_) => setState(() => _filtreReservation = entry.key),
            )).toList(),
          ),
          const SizedBox(height: 20),
          if (_chargementReservations)
            const Center(child: CircularProgressIndicator(color: vert))
          else if (_erreurReservations != null)
            Column(children: [
              Text(_erreurReservations!, textAlign: TextAlign.center),
              TextButton(onPressed: chargerReservations,
                  child: const Text('Réessayer')),
            ])
          else if (reservations.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Column(children: [
                Icon(Icons.receipt_long_outlined, size: 55, color: vert),
                SizedBox(height: 12),
                Text('Aucune réservation pour ce statut.'),
              ]),
            )
          else
            ...reservations.map(carteReservation),
        ],
      ),
    );
  }

  bool _annulationEnCours = false;

  Future<void> confirmerAnnulation(int id) async {
    if (_annulationEnCours) return;
    setState(() => _annulationEnCours = true);
    try {
      final confirme = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Annuler la réservation ?'),
          content: const Text('La quantité réservée sera remise en stock.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Conserver')),
            TextButton(onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Oui, annuler', style: TextStyle(color: Colors.red))),
          ],
        ),
      );
      if (!mounted || confirme != true) return;
      await ApiService.annulerReservation(id);
      if (!mounted) return;
      setState(() => _filtreReservation = 'annulee');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Réservation annulée avec succès.'),
        backgroundColor: vert,
      ));
      await Future.wait([chargerReservations(), chargerAliments()]);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString().replaceFirst('Exception: ', '')),
        backgroundColor: Colors.red,
      ));
      await chargerReservations();
    } finally {
      if (mounted) setState(() => _annulationEnCours = false);
    }
  }

  Widget carteReservation(dynamic reservation) {
    final aliment = reservation['aliment'];
    final image = urlImage(aliment['image']);
    final statut = reservation['statut'].toString();
    final couleur = switch (statut) {
      'en_attente' => const Color(0xFF9A6700),
      'confirmee' => vert,
      'refusee' || 'annulee' => Colors.red.shade700,
      'recuperee' => Colors.blue.shade700,
      _ => Colors.grey.shade700,
    };
    final date = DateTime.tryParse(
        reservation['date_reservation'].toString())?.toLocal();
    final dateTexte = date == null ? 'Non renseignée' :
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    final montant = reservation['montant_total'];
    final prix = aliment['type_offre'] == 'don' ? 'Gratuit' :
        montant == null ? 'Non renseigné' : '$montant FCFA';
    const placeholder = ColoredBox(color: vertClair,
        child: Center(child: Icon(Icons.restaurant, color: vert)));
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(width: 75, height: 75,
                  child: image == null ? placeholder : Image.network(image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => placeholder)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text((aliment['nom'] ?? '').toString(), style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.bold, color: vert)),
                  Text("Quantité réservée : ${reservation['quantite']}"),
                  const SizedBox(height: 6),
                  Text(statuts[statut] ?? statut,
                    style: TextStyle(color: couleur, fontWeight: FontWeight.bold)),
                ],
              )),
            ]),
            const Divider(height: 25),
            Text('Montant total : $prix', style: const TextStyle(
              color: vert, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Date de réservation : $dateTexte'),
            Text("Commerçant : ${aliment['nom_commercant'] ?? 'Non renseigné'}"),
            if (statut == 'en_attente') ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _annulationEnCours ? null :
                    () => confirmerAnnulation(reservation['id'] as int),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Annuler la réservation'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFC62828),
                    backgroundColor: const Color(0xFFFFF1F0),
                    side: const BorderSide(color: Color(0xFFE8B4B4)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
void afficherInformation(
  String titre,
  IconData icone,
  String contenu,
) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: beige,
      icon: Icon(
        icone,
        color: vert,
        size: 50,
      ),
      title: Text(
        titre,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: vert,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Text(
          contenu,
          style: const TextStyle(
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text(
            'Fermer',
            style: TextStyle(color: vert),
          ),
        ),
      ],
    ),
  );
}
  // PAGE PROFIL
  Widget pageProfil() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 15),

        const CircleAvatar(
          radius: 45,
          backgroundColor: vertClair,
          child: Icon(
            Icons.person,
            size: 50,
            color: vert,
          ),
        ),

        const SizedBox(height: 15),

        Text(
          widget.username,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: vert,
          ),
        ),

        const SizedBox(height: 5),

        const Text(
          'Compte client',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),

        const SizedBox(height: 30),


        optionProfil(
  Icons.info_outline,
  'À propos de FoodShare Mali',
  () {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: beige,
        icon: const Icon(
          Icons.eco,
          color: vert,
          size: 55,
        ),
        title: const Text(
          'FoodShare Mali',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: vert,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Version 1.0',
                style: TextStyle(color: Colors.grey),
              ),
              SizedBox(height: 20),
              Text(
                'FoodShare Mali est une application '
                'de lutte contre le gaspillage alimentaire '
                'qui met en relation les commerçants '
                'et les consommateurs au Mali.\n\n'
                'Notre objectif est de donner une seconde '
                'vie aux aliments grâce aux dons et '
                'aux ventes à prix réduits.',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              Text(
                '🌱 Chaque aliment sauvé compte !',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: vert,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Fermer',
              style: TextStyle(color: vert),
            ),
          ),
        ],
      ),
    );
  },
),
        const SizedBox(height: 20),

        OutlinedButton.icon(
          onPressed: deconnexion,
          icon: const Icon(Icons.logout),
          label: const Text('Se déconnecter'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            padding: const EdgeInsets.all(15),
            side: const BorderSide(color: Colors.red),
          ),
        ),
      ],
    );
  }

  Widget optionProfil(
    IconData icone,
    String titre,
    VoidCallback action,
  ) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icone, color: vert),
        title: Text(titre),
        trailing: const Icon(Icons.chevron_right),
        onTap: action,
      ),
    );
  }
}
