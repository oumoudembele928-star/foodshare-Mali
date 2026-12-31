
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ReservationPage extends StatefulWidget {
  final dynamic aliment;

  const ReservationPage({
    super.key,
    required this.aliment,
  });

  @override
  State<ReservationPage> createState() =>
      _ReservationPageState();
}

class _ReservationPageState
    extends State<ReservationPage> {

  static const vert = Color(0xFF234D37);
  static const beige = Color(0xFFFAF9F4);

  int quantite = 1;
  bool chargement = false;

  int get stock =>
      int.tryParse(
        widget.aliment['quantite'].toString(),
      ) ?? 0;

  bool get estDon =>
      widget.aliment['type_offre'] == 'don';

  double get prix =>
      double.tryParse(
        widget.aliment['prix'].toString(),
      ) ?? 0;

  double get total => estDon ? 0 : prix * quantite;

  Future<void> confirmerReservation() async {
    if (chargement || quantite < 1 || quantite > stock) {
      return;
    }

    setState(() {
      chargement = true;
    });

    try {
      final resultat = await ApiService.reserverAliment(
        widget.aliment['id'],
        quantite,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Icon(
            Icons.check_circle,
            color: vert,
            size: 70,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Réservation réussie !',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: vert,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                resultat['message'].toString(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                'Votre réservation est en attente '
                'de confirmation du commerçant.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Terminer',
                style: TextStyle(color: vert),
              ),
            ),
          ],
        ),
      );

      if (!mounted) return;

      Navigator.pop(context, true);

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          chargement = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,

      appBar: AppBar(
        title: const Text('Réservation'),
        backgroundColor: beige,
        foregroundColor: vert,
        elevation: 0,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(
            Icons.shopping_basket_outlined,
            size: 65,
            color: vert,
          ),

          const SizedBox(height: 20),

          Text(
            widget.aliment['nom'].toString(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: vert,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            estDon
                ? 'Don gratuit'
                : '${prix.toStringAsFixed(0)} FCFA / unité',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              color: vert,
            ),
          ),

          const SizedBox(height: 30),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  'Quantité disponible : $stock',
                  style: const TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Quantité à réserver',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: vert,
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed:
                          quantite > 1 && !chargement
                              ? () {
                                  setState(() {
                                    quantite--;
                                  });
                                }
                              : null,
                      icon: const Icon(
                        Icons.remove_circle_outline,
                        size: 35,
                      ),
                      color: vert,
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                      ),
                      child: Text(
                        '$quantite',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: vert,
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed:
                          quantite < stock && !chargement
                              ? () {
                                  setState(() {
                                    quantite++;
                                  });
                                }
                              : null,
                      icon: const Icon(
                        Icons.add_circle_outline,
                        size: 35,
                      ),
                      color: vert,
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Montant total',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      estDon
                          ? 'Gratuit'
                          : '${total.toStringAsFixed(0)} FCFA',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: vert,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE8EDE4),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: vert),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Votre réservation devra être '
                    'confirmée par le commerçant.',
                    style: TextStyle(color: vert),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: chargement || stock < 1
                  ? null
                  : confirmerReservation,
              style: ElevatedButton.styleFrom(
                backgroundColor: vert,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: chargement
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Confirmer ma réservation',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
