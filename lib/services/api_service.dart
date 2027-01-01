import 'dart:convert';

import 'package:http/http.dart' as http;

import 'storage_service.dart';

class ApiService {
  static const baseUrl = 'http://127.0.0.1:8080/api';
  static Future<String>? _refreshEnCours;
  static dynamic decoder(http.Response r) {
    if (r.body.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(r.bodyBytes));
    } catch (_) {
      return null;
    }
  }

  static dynamic verifier(http.Response r) {
    final d = decoder(r);
    if (r.statusCode >= 200 && r.statusCode < 300) return d;
    if (r.statusCode == 401) {
      throw Exception('Session expirée. Reconnectez-vous.');
    }
    throw Exception(
      d is Map
          ? (d['message'] ?? d['detail'] ?? d.toString())
          : d is List
          ? d.join(' ')
          : 'Erreur serveur (${r.statusCode}).',
    );
  }

  static Future<String> renouveler() async {
    final generation = StorageService.generation;
    final refresh = await StorageService.getRefreshToken();
    if (refresh == null) throw Exception('Veuillez vous reconnecter.');
    final r = await http
        .post(
          Uri.parse('$baseUrl/token/refresh/'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'refresh': refresh}),
        )
        .timeout(const Duration(seconds: 15));
    final d = verifier(r);
    if (generation != StorageService.generation) {
      throw Exception('Session modifiée.');
    }
    await StorageService.enregistrerAccessToken(d['access']);
    if (d['refresh'] != null) {
      await StorageService.enregistrerRefreshToken(d['refresh']);
    }
    return d['access'] as String;
  }

  static Future<dynamic> requete(
    String chemin, {
    String methode = 'GET',
    Map<String, dynamic>? data,
    bool auth = true,
    String? photo,
    String champPhoto = 'image',
    bool multipart = false,
  }) async {
    final generation = StorageService.generation;
    Future<http.Response> envoyer(String? token) async {
      final uri = Uri.parse('$baseUrl/$chemin');
      final headers = {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
      if (multipart) {
        final req = http.MultipartRequest(methode, uri)
          ..headers.addAll(headers);
        data?.forEach((k, v) {
          if (v != null) req.fields[k] = v.toString();
        });
        if (photo != null) {
          req.files.add(await http.MultipartFile.fromPath(champPhoto, photo));
        }
        return http.Response.fromStream(await req.send())
            .timeout(const Duration(seconds: 45));
      }
      final req = http.Request(methode, uri)..headers.addAll(headers);
      if (data != null) {
        req.headers['Content-Type'] = 'application/json';
        req.body = jsonEncode(data);
      }
      return http.Response.fromStream(await req.send())
          .timeout(const Duration(seconds: 15));
    }

    final token = auth ? await StorageService.getAccessToken() : null;
    if (auth && token == null) throw Exception('Veuillez vous reconnecter.');
    var r = await envoyer(token).timeout(const Duration(seconds: 60));
    if (auth && r.statusCode == 401) {
      if (generation != StorageService.generation) {
        throw Exception('Session modifiée.');
      }
      final actuel = await StorageService.getAccessToken();
      String nouveau;
      if (actuel != null && actuel != token) {
        nouveau = actuel;
      } else {
        final f = _refreshEnCours ??= renouveler();
        try {
          nouveau = await f;
        } finally {
          if (identical(_refreshEnCours, f)) _refreshEnCours = null;
        }
      }
      if (generation != StorageService.generation) {
        throw Exception('Session modifiée.');
      }
      r = await envoyer(nouveau).timeout(const Duration(seconds: 60));
    }
    return verifier(r);
  }

  static List<dynamic> liste(dynamic d) =>
      d is List ? d : List<dynamic>.from(d['results']);
  static Future<Map<String, dynamic>> connexion(
    String username,
    String password,
  ) async => Map<String, dynamic>.from(
    await requete(
      'connexion/',
      methode: 'POST',
      auth: false,
      data: {'username': username, 'password': password},
    ),
  );
  static Future<List<dynamic>> getAliments() async =>
      liste(await requete('aliments/', auth: false));
  static Future<Map<String, dynamic>> reserverAliment(
    int alimentId,
    int quantite,
  ) async => Map<String, dynamic>.from(
    await requete(
      'aliments/$alimentId/reserver/',
      methode: 'POST',
      data: {'quantite': quantite},
    ),
  );
  static Future<List<dynamic>> getMesReservations() async =>
      liste(await requete('mes-reservations/'));
  static Future<void> annulerReservation(int reservationId) async {
    await requete('reservations/$reservationId/annuler/', methode: 'POST');
  }
// ==========================================
// SIGNALER UN ALIMENT
// ==========================================

static Future<void> signalerAliment({
  required int alimentId,
  required String motif,
  String description = '',
}) async {
  await requete(
    'aliments/$alimentId/signaler/',
    methode: 'POST',
    data: {
      'motif': motif,
      'description': description.trim(),
    },
  );
}
  static Future<Map<String, dynamic>> getProfilCommercant(
    int commercantId,
  ) async => Map<String, dynamic>.from(
    await requete('profil-commercant/$commercantId/', auth: false),
  );
  static Future<Map<String, dynamic>> tableauCommercant() async =>
      Map<String, dynamic>.from(await requete('commercant/tableau/'));
  static Future<void> sauverPublication(
    Map<String, dynamic> data, {
    int? id,
    String? photo,
  }) async {
    await requete(
      id == null ? 'commercant/publications/' : 'commercant/publications/$id/',
      methode: id == null ? 'POST' : 'PATCH',
      data: data,
      photo: photo,
      multipart: true,
    );
  }

  static Future<void> supprimerPublication(int id) async {
    await requete('commercant/publications/$id/', methode: 'DELETE');
  }

  static Future<void> actionReservation(int id, String action) async {
    await requete('commercant/reservations/$id/$action/', methode: 'POST');
  }

  static Future<void> sauverBoutique(
    Map<String, dynamic> data,
    String? photo,
  ) async {
    await requete(
      'commercant/boutique/',
      methode: 'PATCH',
      data: data,
      photo: photo,
      champPhoto: 'photo_boutique',
      multipart: true,
    );
  }

  static Future<void> inscription({
    required String username,
    required String email,
    required String telephone,
    required String typeUtilisateur,
    required String password1,
    required String password2,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/inscription/'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({
            'username': username,
            'email': email,
            'telephone': telephone,
            'type_utilisateur': typeUtilisateur,
            'password1': password1,
            'password2': password2,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 201) {
      return;
    }

    dynamic resultat;

    try {
      resultat = jsonDecode(response.body);
    } catch (_) {
      throw Exception('Impossible de communiquer avec le serveur.');
    }

    if (resultat is Map && resultat['erreurs'] is Map) {
      final erreurs = resultat['erreurs'] as Map;
      final messages = <String>[];

      for (final liste in erreurs.values) {
        if (liste is List) {
          for (final erreur in liste) {
            if (erreur is Map) {
              messages.add(erreur['message'].toString());
            }
          }
        }
      }

      if (messages.isNotEmpty) {
        throw Exception(messages.join('\n'));
      }
    }

    throw Exception('Impossible de créer le compte.');
  }
}
