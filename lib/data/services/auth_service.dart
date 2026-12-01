import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String? _accessToken;

  //Future= js promise/c# task

  //Salvataggio di accessToken in ram e refreshToken in secureStorage

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: 'refreshToken', value: refreshToken);
    _accessToken = accessToken;
  }

  //getter aToken (i getter sono computed)
  String? get accessToken => _accessToken;

  //async per refToken
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: 'refreshToken');
  }

  Future<bool> hasRefreshToken() async {
    final refTok = await getRefreshToken();
    return refTok != null && refTok.isNotEmpty;
  }

  //logout/elimina token
  Future<void> deleteTokens() async {
    _accessToken = null;
    return await _storage.delete(key: 'refreshToken');
  }
}
