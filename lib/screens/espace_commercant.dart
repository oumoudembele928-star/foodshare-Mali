import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';
import '../services/storage_service.dart';

const vert = Color(0xFF176038);
const beige = Color(0xFFFAF9F4);
const clair = Color(0xFFE8EDE4);
String texte(dynamic v) => v?.toString() ?? '';
String dateTexte(dynamic v) {
  final d = DateTime.tryParse(texte(v))?.toLocal();
  return d == null
      ? 'Non renseignée'
      : '${d.day}/${d.month}/${d.year} à ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

Widget photoServeur(
  dynamic v, {
  double hauteur = 140,
  IconData icone = Icons.restaurant,
}) {
  final base = Uri.parse(ApiService.baseUrl);
  var uri = base.resolve(texte(v));
  if (['localhost', '127.0.0.1'].contains(uri.host)) {
    uri = uri.replace(host: base.host);
  }
  Widget vide() => Container(
    color: clair,
    height: hauteur,
    child: Center(child: Icon(icone, color: vert, size: 42)),
  );
  return texte(v).isEmpty
      ? vide()
      : Image.network(
          uri.toString(),
          height: hauteur,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => vide(),
        );
}

class EspaceCommercantPage extends StatefulWidget {
  final String username;
  const EspaceCommercantPage({super.key, required this.username});
  @override
  State<EspaceCommercantPage> createState() => _EspaceCommercantPageState();
}

class _EspaceCommercantPageState extends State<EspaceCommercantPage> {
  int index = 0;
  bool chargement = true, occupe = false, publications = false;
  String? erreur;
  String filtre = 'toutes';
  String recherche = '';
  Map<String, dynamic> profil = {};
  List<dynamic> aliments = [], demandes = [];
  final statuts = {
    'toutes': 'Toutes',
    'en_attente': 'En attente',
    'confirmee': 'Confirmées',
    'refusee': 'Refusées',
    'annulee': 'Annulées',
    'recuperee': 'Récupérées',
  };
  @override
  void initState() {
    super.initState();
    charger();
  }

  Future<void> charger() async {
    if (!mounted) return;
    setState(() {
      chargement = true;
      erreur = null;
    });
    try {
      final d = await ApiService.tableauCommercant();
      if (!mounted) return;
      setState(() {
        profil = Map<String, dynamic>.from(d['profil']);
        aliments = List.from(d['aliments']);
        demandes = List.from(d['reservations']);
      });
    } catch (e) {
      if (mounted) setState(() => erreur = texte(e));
    } finally {
      if (mounted) setState(() => chargement = false);
    }
  }

  void message(String s) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
    }
  }

  void page(int i, {bool pubs = false, String? statut}) {
    setState(() {
      index = i;
      publications = pubs;
      if (statut != null) filtre = statut;
    });
    charger();
  }

  Future<void> deconnexion() async {
    await StorageService.deconnexion();
    if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
  }

  Future<void> formulaire({
    Map<String, dynamic>? aliment,
    bool boutique = false,
  }) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormulaireCommercant(
          boutique: boutique,
          initial: boutique ? profil : aliment,
        ),
      ),
    );
    if (ok == true && mounted) await charger();
  }

  Future<void> agir(String titre, Future<void> Function() action) async {
    if (occupe) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(titre),
        content: const Text('Confirmer cette action ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Retour'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted || occupe) return;
    setState(() => occupe = true);
    try {
      await action();
      message('Action effectuée.');
      await charger();
    } catch (e) {
      message(texte(e));
    } finally {
      if (mounted) setState(() => occupe = false);
    }
  }

  Widget bouton(String label, IconData icon, VoidCallback? action) =>
      ElevatedButton.icon(
        onPressed: action,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: vert,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 15),
        ),
      );
  Widget titre(String s) => Text(
    s,
    style: const TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      color: vert,
    ),
  );
  Widget carte(Widget child) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE4E8DF)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.035),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
  Widget menu(IconData i, String s, VoidCallback f) => ListTile(
    leading: Icon(i, color: vert),
    title: Text(s),
    trailing: const Icon(Icons.chevron_right),
    onTap: f,
  );
  int compte(String s) => demandes.where((r) => r['statut'] == s).length;
  String get nom => texte(profil['nom_boutique']).trim().isEmpty
      ? widget.username
      : texte(profil['nom_boutique']);
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: beige,
    appBar: AppBar(
      backgroundColor: beige,
      foregroundColor: vert,
      title: Row(
        children: [
          const Icon(Icons.eco, color: vert),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              publications ? 'Mes publications' : 'FoodShare Mali',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: chargement || occupe ? null : charger,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    drawer: menuLateral(),
    body: SafeArea(
      child: chargement
          ? const Center(child: CircularProgressIndicator(color: vert))
          : erreur != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(erreur!, textAlign: TextAlign.center),
                  ),
                  bouton('Réessayer', Icons.refresh, charger),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: charger,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: publications
                    ? listePublications()
                    : index == 0
                    ? accueil()
                    : index == 1
                    ? reservations()
                    : boutique(),
              ),
            ),
    ),
    bottomNavigationBar: NavigationBar(
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFD7EBD8),
      selectedIndex: index,
      onDestinationSelected: (i) => page(i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home, color: vert),
          label: 'Accueil',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long, color: vert),
          label: 'Demandes',
        ),
        NavigationDestination(
          icon: Icon(Icons.store_outlined),
          selectedIcon: Icon(Icons.store, color: vert),
          label: 'Boutique',
        ),
      ],
    ),
  );
  void afficherInformation(String titre, IconData icone, String contenu) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: beige,
        icon: Icon(icone, color: vert, size: 50),
        title: Text(
          titre,
          textAlign: TextAlign.center,
          style: const TextStyle(color: vert, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Text(
            contenu,
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fermer', style: TextStyle(color: vert)),
          ),
        ],
      ),
    );
  }

  Widget menuLateral() => Drawer(
    backgroundColor: beige,
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        DrawerHeader(
          decoration: const BoxDecoration(color: vert),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.storefront, color: Colors.white, size: 44),
              const SizedBox(height: 10),
              Text(
                nom,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Espace commerçant',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        rubrique(
          Icons.info_outline,
          'À propos de FoodShare Mali',
          'FoodShare Mali lutte contre le gaspillage alimentaire au Mali.\n\n'
              'Les commerçants proposent leurs surplus sous forme de dons ou de ventes à prix réduits.\n\n'
              '🌱 Chaque aliment sauvé compte !',
        ),
        rubrique(
          Icons.help_outline,
          'Aide et assistance',
          '1. Publiez un aliment avec sa quantité, sa date limite et ses informations.\n\n'
              '2. Consultez vos publications pour les modifier ou les désactiver.\n\n'
              '3. Dans Demandes, confirmez ou refusez les réservations.\n\n'
              '4. Marquez une réservation comme récupérée après la remise de l’aliment.\n\n'
              '5. Dans Boutique, modifiez vos informations et vos préférences de contact.',
        ),
        rubrique(
          Icons.description_outlined,
          "Conditions d'utilisation",
          '• Fournir des informations exactes sur les aliments.\n\n'
              '• Respecter les dates limites et les conditions de conservation.\n\n'
              '• Ne pas proposer d’aliments impropres à la consommation.\n\n'
              '• Respecter les réservations et les clients.',
        ),
        rubrique(
          Icons.privacy_tip_outlined,
          'Politique de confidentialité',
          'Les informations du compte servent à gérer la boutique, les publications et les réservations.\n\n'
              'Vous pouvez choisir d’autoriser ou non l’affichage public de vos coordonnées dans votre boutique.\n\n'
              'Ne partagez jamais votre mot de passe.',
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text(
            'Se déconnecter',
            style: TextStyle(color: Colors.red),
          ),
          onTap: () {
            Navigator.pop(context);
            deconnexion();
          },
        ),
      ],
    ),
  );

  Widget rubrique(IconData icone, String titre, String contenu) =>
      menu(icone, titre, () {
        Navigator.pop(context);
        afficherInformation(titre, icone, contenu);
      });

  Widget espace([double h = 12]) => SizedBox(height: h);
  Widget logo(double taille) => Container(
    width: taille,
    height: taille,
    padding: const EdgeInsets.all(4),
    decoration: const BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
    ),
    child: ClipOval(
      child: photoServeur(
        profil['photo_boutique'],
        hauteur: taille,
        icone: Icons.storefront,
      ),
    ),
  );
  Widget section(String label, IconData icone) => Row(
    children: [
      Icon(icone, color: vert),
      const SizedBox(width: 9),
      Expanded(
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: vert,
          ),
        ),
      ),
    ],
  );
  Widget stat(
    int n,
    String label,
    IconData icone,
    Color couleur,
    Color fond,
    VoidCallback action,
  ) => InkWell(
    onTap: action,
    borderRadius: BorderRadius.circular(18),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: couleur, size: 27),
          espace(6),
          Text(
            '$n',
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.w800,
              color: couleur,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    ),
  );
  Widget raccourci(
    IconData icone,
    String label,
    VoidCallback action, {
    int? nombre,
  }) => carte(
    InkWell(
      onTap: action,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: clair,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icone, color: vert),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (nombre != null && nombre > 0) badge('$nombre', Colors.deepOrange),
          const Icon(Icons.chevron_right, color: vert),
        ],
      ),
    ),
  );
  Widget badge(String label, Color couleur) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: couleur.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: couleur,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
    ),
  );
  List<Widget> accueil() => [
    Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF12492D), Color(0xFF388447)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ESPACE COMMERÇANT',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 1.4,
                  ),
                ),
                espace(8),
                Text(
                  'Bienvenue, $nom !',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                espace(6),
                const Text(
                  'Gérez votre boutique en toute simplicité.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          logo(82),
        ],
      ),
    ),
    espace(22),
    section('Aperçu de mon activité', Icons.bar_chart),
    espace(),
    Row(
      children: [
        Expanded(
          child: stat(
            aliments.length,
            'Publications',
            Icons.inventory_2_outlined,
            vert,
            const Color(0xFFE4EFDA),
            () => page(0, pubs: true),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: stat(
            compte('en_attente'),
            'En attente',
            Icons.schedule,
            Colors.deepOrange,
            const Color(0xFFFFEAD8),
            () => page(1, statut: 'en_attente'),
          ),
        ),
      ],
    ),
    espace(10),
    Row(
      children: [
        Expanded(
          child: stat(
            compte('confirmee'),
            'Confirmées',
            Icons.check_circle_outline,
            vert,
            const Color(0xFFE1F1E1),
            () => page(1, statut: 'confirmee'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: stat(
            compte('recuperee'),
            'Récupérées',
            Icons.shopping_bag_outlined,
            const Color(0xFF176B70),
            const Color(0xFFE0F0EF),
            () => page(1, statut: 'recuperee'),
          ),
        ),
      ],
    ),
    espace(16),
    bouton('Publier un aliment', Icons.add, () => formulaire()),
    espace(24),
    section('Gestion de la boutique', Icons.storefront),
    espace(),
    raccourci(
      Icons.inventory_2_outlined,
      'Mes publications',
      () => page(0, pubs: true),
    ),
    espace(),
    const Text(
      '🌱 Ensemble contre le gaspillage alimentaire.',
      textAlign: TextAlign.center,
      style: TextStyle(color: vert, fontSize: 12),
    ),
  ];
  Widget miniature(dynamic image, {double taille = 94}) => SizedBox(
    width: taille,
    height: taille,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: photoServeur(image, hauteur: taille),
    ),
  );
  Widget detail(IconData icone, String label) => Padding(
    padding: const EdgeInsets.only(top: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icone, size: 16, color: vert),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF45554B)),
          ),
        ),
      ],
    ),
  );
  Widget actionBouton(
    String label,
    IconData icone,
    Color couleur,
    VoidCallback? action, {
    bool plein = false,
  }) => plein
      ? FilledButton.icon(
          onPressed: action,
          style: FilledButton.styleFrom(
            backgroundColor: couleur,
            foregroundColor: Colors.white,
          ),
          icon: Icon(icone, size: 17),
          label: Text(label),
        )
      : OutlinedButton.icon(
          onPressed: action,
          style: OutlinedButton.styleFrom(
            foregroundColor: couleur,
            side: BorderSide(color: couleur.withValues(alpha: .45)),
          ),
          icon: Icon(icone, size: 17),
          label: Text(label),
        );
  List<Widget> listePublications() {
    final liste = aliments
        .where(
          (a) =>
              texte(a['nom']).toLowerCase().contains(recherche.toLowerCase()),
        )
        .toList();
    return [
      section(
        'Mes publications (${aliments.length})',
        Icons.inventory_2_outlined,
      ),
      espace(),
      TextField(
        onChanged: (v) => setState(() => recherche = v),
        decoration: InputDecoration(
          hintText: 'Rechercher un aliment...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      espace(),
      bouton('Publier un aliment', Icons.add, () => formulaire()),
      espace(),
      if (liste.isEmpty) carte(const Text('Aucune publication trouvée.')),
      ...liste.map((a) {
        final bloque = a['masque_par_admin'] == true;
        final expire = a['est_expire'] == true;
        final actif = a['disponible'] == true;
        final stock = int.tryParse(texte(a['quantite'])) ?? 0;
        final statut = bloque
            ? 'Bloquée'
            : expire
            ? 'Expirée'
            : !actif
            ? 'Désactivée'
            : stock == 0
            ? 'Épuisée'
            : 'Disponible';
        return carte(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  miniature(a['image']),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        badge(
                          statut,
                          statut == 'Disponible'
                              ? vert
                              : bloque
                              ? Colors.red
                              : Colors.blueGrey,
                        ),
                        espace(5),
                        Text(
                          texte(a['nom']),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        detail(
                          Icons.sell_outlined,
                          a['type_offre'] == 'don'
                              ? 'Don gratuit'
                              : '${a['prix']} FCFA',
                        ),
                        detail(Icons.inventory_2_outlined, 'Quantité : $stock'),
                        detail(
                          Icons.calendar_today_outlined,
                          dateTexte(a['date_limite']),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              espace(),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  actionBouton(
                    'Modifier',
                    Icons.edit_outlined,
                    vert,
                    bloque || occupe
                        ? null
                        : () =>
                              formulaire(aliment: Map<String, dynamic>.from(a)),
                  ),
                  actionBouton(
                    'Supprimer',
                    Icons.delete_outline,
                    Colors.red,
                    bloque || occupe
                        ? null
                        : () => agir(
                            'Supprimer cet aliment',
                            () => ApiService.supprimerPublication(a['id']),
                          ),
                  ),
                  actionBouton(
                    actif ? 'Désactiver' : 'Activer',
                    Icons.visibility_outlined,
                    Colors.blueGrey,
                    bloque || occupe
                        ? null
                        : () => agir(
                            'Changer la disponibilité',
                            () => ApiService.sauverPublication({
                              'disponible': !actif,
                            }, id: a['id']),
                          ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    ];
  }

  Color couleurStatut(String s) => switch (s) {
    'en_attente' => Colors.deepOrange,
    'refusee' => Colors.red,
    'annulee' => Colors.blueGrey,
    'recuperee' => const Color(0xFF176B70),
    _ => vert,
  };
  List<Widget> reservations() {
    final liste = demandes
        .where((r) => filtre == 'toutes' || r['statut'] == filtre)
        .toList();
    return [
      section('Réservations reçues', Icons.receipt_long_outlined),
      espace(6),
      const Text('Suivez et gérez les demandes de vos clients.'),
      espace(),
        Wrap(
  spacing: 8,
  runSpacing: 6,
  children: statuts.entries.map((e) {
    return ChoiceChip(
      label: Text(
        e.key == 'en_attente'
            ? '${e.value} (${compte(e.key)})'
            : e.value,
      ),
      selected: filtre == e.key,
      selectedColor: vert,
      backgroundColor: Colors.white,
      showCheckmark: false,
      labelStyle: TextStyle(
        color: filtre == e.key
            ? Colors.white
            : vert,
        fontSize: 12,
      ),
      onSelected: (_) {
        setState(() => filtre = e.key);
      },
    );
  }).toList(),
),
      
      espace(),
      if (liste.isEmpty)
        carte(const Text('Aucune réservation pour ce statut.')),
      ...liste.map((r) {
        final s = texte(r['statut']);
        final a = r['aliment'];
        Widget action(
          String label,
          String code,
          IconData icone,
          Color c, {
          bool plein = false,
        }) => actionBouton(
          label,
          icone,
          c,
          occupe
              ? null
              : () => agir(
                  label,
                  () => ApiService.actionReservation(r['id'], code),
                ),
          plein: plein,
        );
        return carte(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  miniature(a['image']),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          texte(a['nom']),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        detail(
                          Icons.person_outline,
                          'Client : ${r['nom_client']}',
                        ),
                        detail(
                          Icons.inventory_2_outlined,
                          'Quantité : ${r['quantite']}',
                        ),
                        detail(
                          Icons.payments_outlined,
                          a['type_offre'] == 'don'
                              ? 'Don gratuit'
                              : 'Total actuel : ${r['montant_total']} FCFA',
                        ),
                        detail(
                          Icons.calendar_today_outlined,
                          dateTexte(r['date_reservation']),
                        ),
                        espace(8),
                        badge(
                          s == 'annulee'
                              ? 'Annulée'
                              : texte(r['statut_affichage']),
                          couleurStatut(s),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (s == 'en_attente' || s == 'confirmee') ...[
                espace(),
                const Divider(),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (s == 'en_attente') ...[
                      action(
                        'Confirmer',
                        'confirmer',
                        Icons.check,
                        vert,
                        plein: true,
                      ),
                      action('Refuser', 'refuser', Icons.close, Colors.red),
                    ],
                    if (s == 'confirmee') ...[
                      action(
                        'Marquer récupérée',
                        'recuperer',
                        Icons.check_circle,
                        vert,
                        plein: true,
                      ),
                      action('Annuler', 'annuler', Icons.close, Colors.red),
                    ],
                  ],
                ),
              ],
            ],
          ),
        );
      }),
    ];
  }

  Widget infoBoutique(IconData icone, String label, dynamic valeur) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icone, color: vert),
    title: Text(
      label,
      style: const TextStyle(fontSize: 12, color: Colors.grey),
    ),
    subtitle: Text(
      texte(valeur).trim().isEmpty ? 'Non renseigné' : texte(valeur),
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Color(0xFF24382C),
      ),
    ),
  );
  List<Widget> boutique() => [
    Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          height: 132,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF12492D), Color(0xFF69A45B)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Center(
            child: Icon(Icons.eco_outlined, color: Colors.white24, size: 95),
          ),
        ),
        Padding(padding: const EdgeInsets.only(top: 65), child: logo(120)),
      ],
    ),
    espace(8),
    Text(
      nom,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 29,
        fontWeight: FontWeight.w900,
        color: vert,
      ),
    ),
    espace(6),
    Text(
      texte(profil['description_boutique']),
      textAlign: TextAlign.center,
      style: const TextStyle(color: Color(0xFF536359)),
    ),
    espace(22),
    section('Informations professionnelles', Icons.storefront),
    espace(),
    carte(
      Column(
        children: [
          infoBoutique(
            Icons.person_outline,
            'Responsable',
            profil['responsable'],
          ),
          const Divider(height: 1),
          infoBoutique(
            Icons.location_on_outlined,
            'Adresse',
            profil['adresse'],
          ),
          const Divider(height: 1),
          infoBoutique(Icons.phone_outlined, 'Téléphone', profil['telephone']),
          const Divider(height: 1),
          infoBoutique(
            Icons.chat_outlined,
            'WhatsApp',
            profil['telephone_whatsapp'],
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.verified_user_outlined, color: vert),
            title: const Text('Contact public'),
            subtitle: Text(
              profil['autoriser_contact'] == true ? 'Autorisé' : 'Non autorisé',
            ),
            trailing: Icon(
              profil['autoriser_contact'] == true
                  ? Icons.check_circle
                  : Icons.lock_outline,
              color: vert,
            ),
          ),
        ],
      ),
    ),
    bouton(
      'Modifier ma boutique',
      Icons.edit_outlined,
      () => formulaire(boutique: true),
    ),
  ];
}

class FormulaireCommercant extends StatefulWidget {
  final bool boutique;
  final Map<String, dynamic>? initial;
  const FormulaireCommercant({super.key, required this.boutique, this.initial});
  @override
  State<FormulaireCommercant> createState() => _FormulaireCommercantState();
}

class _FormulaireCommercantState extends State<FormulaireCommercant> {
  final cle = GlobalKey<FormState>();
  final champs = <String, TextEditingController>{};
  String offre = 'don';
  bool contact = false, occupe = false;
  DateTime? limite;
  XFile? photo;
  Map<String, String> get labels => widget.boutique
      ? {
          'nom_boutique': 'Nom de la boutique',
          'adresse': 'Adresse',
          'telephone': 'Téléphone',
          'telephone_whatsapp': 'WhatsApp',
          'description_boutique': 'Description',
        }
      : {
          'nom': 'Nom de l’aliment',
          'description': 'Description',
          'quantite': 'Quantité disponible',
          'prix': 'Prix en FCFA',
          'conditions_conservation': 'Conditions de conservation',
          'lieu_recuperation': 'Lieu de récupération',
          'allergenes': 'Allergènes',
        };
  @override
  void initState() {
    super.initState();
    for (final k in labels.keys) {
      champs[k] = TextEditingController(
        text: texte(
          widget.initial?[k] ??
              (k == 'prix'
                  ? 0
                  : k == 'quantite'
                  ? 1
                  : ''),
        ),
      );
    }
    offre = texte(widget.initial?['type_offre'] ?? 'don');
    contact = widget.initial?['autoriser_contact'] == true;
    limite = DateTime.tryParse(texte(widget.initial?['date_limite']))
        ?.toLocal();
  }

  @override
  void dispose() {
    for (final c in champs.values) {
      c.dispose();
    }
    super.dispose();
  }

  void message(String s) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
    }
  }

  Future<void> choisirPhoto() async {
    try {
      final p = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (mounted && p != null) setState(() => photo = p);
    } catch (e) {
      message(texte(e));
    }
  }

  Future<void> choisirDate() async {
    final now = DateTime.now();
    final debut = limite != null && limite!.isAfter(now) ? limite! : now;
    final d = await showDatePicker(
      context: context,
      initialDate: debut,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 10),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(debut),
    );
    if (t != null && mounted) {
      setState(
        () => limite = DateTime(d.year, d.month, d.day, t.hour, t.minute),
      );
    }
  }

  Future<void> sauver() async {
    if (occupe || !cle.currentState!.validate()) return;
    final data = <String, dynamic>{
      for (final e in champs.entries) e.key: e.value.text.trim(),
    };
    if (widget.boutique) {
      data['autoriser_contact'] = contact;
    } else {
      if (limite == null || !limite!.isAfter(DateTime.now())) {
        message('Choisissez une date limite future.');
        return;
      }
      data['type_offre'] = offre;
      data['prix'] = offre == 'don'
          ? '0'
          : texte(data['prix']).replaceAll(',', '.');
      data['date_limite'] = limite!.toUtc().toIso8601String();
      if (widget.initial != null) {
        data['stock_initial'] = widget.initial!['quantite'];
      }
    }
    setState(() => occupe = true);
    try {
      if (widget.boutique) {
        await ApiService.sauverBoutique(data, photo?.path);
      } else {
        await ApiService.sauverPublication(
          data,
          id: widget.initial?['id'],
          photo: photo?.path,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      message(texte(e));
    } finally {
      if (mounted) setState(() => occupe = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: beige,
    appBar: AppBar(
      backgroundColor: beige,
      foregroundColor: vert,
      title: Text(
        widget.boutique
            ? 'Modifier ma boutique'
            : widget.initial == null
            ? 'Publier un aliment'
            : 'Modifier la publication',
      ),
    ),
    body: Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: vert),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
      child: Form(
        key: cle,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (photo != null)
              Image.file(File(photo!.path), height: 160, fit: BoxFit.cover)
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: photoServeur(
                  widget.initial?[widget.boutique ? 'photo_boutique' : 'image'],
                  hauteur: 180,
                ),
              ),
            OutlinedButton.icon(
              onPressed: occupe ? null : choisirPhoto,
              icon: const Icon(Icons.photo_library),
              label: const Text('Choisir une photo'),
            ),
            if (!widget.boutique)
              DropdownButtonFormField<String>(
                initialValue: offre,
                decoration: const InputDecoration(labelText: 'Type d’offre'),
                items: const [
                  DropdownMenuItem(value: 'don', child: Text('Don gratuit')),
                  DropdownMenuItem(
                    value: 'vente',
                    child: Text('Vente à prix réduit'),
                  ),
                ],
                onChanged: occupe ? null : (v) => setState(() => offre = v!),
              ),
            ...labels.entries
                .where((e) => e.key != 'prix' || offre == 'vente')
                .map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: TextFormField(
                      controller: champs[e.key],
                      enabled: !occupe,
                      decoration: InputDecoration(
                        labelText: e.value,
                        border: const OutlineInputBorder(),
                      ),
                      maxLines:
                          e.key.contains('description') ||
                              e.key == 'conditions_conservation'
                          ? 3
                          : 1,
                      keyboardType: e.key == 'quantite' || e.key == 'prix'
                          ? const TextInputType.numberWithOptions(decimal: true)
                          : TextInputType.text,
                      validator: (v) {
                        final s = v?.trim() ?? '';
                        if ([
                              'nom',
                              'description',
                              'conditions_conservation',
                            ].contains(e.key) &&
                            s.isEmpty) {
                          return 'Champ obligatoire';
                        }
                        if (e.key == 'quantite') {
                          final n = int.tryParse(s);
                          if (n == null || n < (widget.initial == null ? 1 : 0)) {
                            return 'Quantité invalide';
                          }
                        }
                        if (e.key == 'prix') {
                          final n = double.tryParse(s.replaceAll(',', '.'));
                          if (n == null || !n.isFinite || n <= 0) {
                            return 'Prix positif obligatoire';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                ),
            if (widget.boutique)
              SwitchListTile(
                title: const Text('Autoriser l’affichage de mes coordonnées'),
                value: contact,
                onChanged: occupe ? null : (v) => setState(() => contact = v),
              )
            else
              ListTile(
                title: const Text('Date et heure limites'),
                subtitle: Text(dateTexte(limite?.toIso8601String())),
                trailing: const Icon(Icons.calendar_month),
                onTap: occupe ? null : choisirDate,
              ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: occupe ? null : sauver,
              style: FilledButton.styleFrom(
                backgroundColor: vert,
                padding: const EdgeInsets.all(16),
              ),
              child: Text(occupe ? 'Enregistrement…' : 'Enregistrer'),
            ),
          ],
        ),
      ),
    ),
  );
}
