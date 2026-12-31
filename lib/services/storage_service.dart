import 'package:flutter_secure_storage/flutter_secure_storage.dart';
class StorageService {
  static const _storage = FlutterSecureStorage();
  static int generation = 0;
  static Future<void> enregistrerSession(Map<String,dynamic> resultat) async {
    generation++;
    final u = resultat['utilisateur'];
    await _storage.write(key:'access',value:resultat['access']);
    await _storage.write(key:'refresh',value:resultat['refresh']);
    await _storage.write(key:'username',value:u['username']);
    await _storage.write(key:'type_utilisateur',value:u['type_utilisateur']);
  }
  static Future<String?> getAccessToken() => _storage.read(key:'access');
  static Future<String?> getRefreshToken() => _storage.read(key:'refresh');
  static Future<String?> getUsername() => _storage.read(key:'username');
  static Future<String?> getTypeUtilisateur() => _storage.read(key:'type_utilisateur');
  static Future<void> enregistrerAccessToken(String token) => _storage.write(key:'access',value:token);
  static Future<void> enregistrerRefreshToken(String token) => _storage.write(key:'refresh',value:token);
  static Future<void> deconnexion() async {
    generation++;
    for(final key in ['access','refresh','username','type_utilisateur']) { await _storage.delete(key:key); }
  }
}
