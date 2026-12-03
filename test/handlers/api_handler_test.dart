import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_application_1/data/services/api_handler.dart';
import 'package:flutter_application_1/data/services/auth_service.dart';

class FakeAuthService extends AuthService {
  String? _accessToken;
  String? _refreshToken = 'refresh_A';

  int saveCount = 0;

  @override
  String? get accessToken => _accessToken;

  @override
  Future<String?> getRefreshToken() async {
    return _refreshToken;
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    saveCount++;

    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  @override
  Future<void> deleteTokens() async {
    _accessToken = null;
    _refreshToken = null;
  }
}

void main() {
  test(
    'Tre refresh simultanei devono generare una sola richiesta HTTP',
    () async {
      final auth = FakeAuthService();

      final completer = Completer<http.Response>();

      final requestStarted = Completer<void>();
      int requestCount = 0;

      final client = MockClient((request) async {
        requestCount++;

        // Simuliamo un ritardo del backend.
        if (!requestStarted.isCompleted) {
          requestStarted.complete();
        }
        return completer.future;
      });

      final handler = ApiHandler(auth, client: client);

      // Avviamo tre refresh senza attendere il completamento.
      final future1 = handler.refreshTokens();
      final future2 = handler.refreshTokens();
      final future3 = handler.refreshTokens();

      await requestStarted.future;

      // Verifichiamo che sia partita una sola richiesta.
      expect(requestCount, 1);

      // Verifica diagnostica: non deve interrompere il test.

      // Simuliamo la risposta del backend.
      expect(requestCount, 1);
      expect(completer.isCompleted, false);
      completer.complete(
        http.Response(
          jsonEncode({
            'utenza': {
              'id': 1,
              'idRuolo': 1,
              'cognome': "cognome",
              'nome': "nome",
              'codiceFiscale': "codiceFiscale",
              'email': "email",
              'ruolo': "ruolo",
            },
            'accessToken': 'access_B',
            'refreshToken': 'refresh_B',
            'expiresIn': 3600,
            'tokenType': 'Bearer',
            'refreshExpiresAt': '2027-12-03T14:00:00Z',
            'message': 'Success',
          }),
          200,
        ),
      );
      expect(completer.isCompleted, true);

      final results = await Future.wait([future1, future2, future3]);

      expect(requestCount, 1);
      expect(auth.saveCount, 1);
      expect(auth.accessToken, 'access_B');

      expect(results.length, 3);

      expect(results.every((r) => r.refreshToken == 'refresh_B'), isTrue);

      client.close();
    },
  );
}
