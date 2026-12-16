import 'dart:convert';

//librerie esterne
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
//core
import 'package:flutter_application_1/core/config/api_config.dart';
import 'package:flutter_application_1/core/exceptions/invalid_refresh_token_exception.dart';
import 'package:flutter_application_1/data/services/auth_service.dart';
//data
import 'package:flutter_application_1/data/models/login_dto.dart';
import 'package:flutter_application_1/data/models/login_response_dto.dart';
import 'package:flutter_application_1/data/models/output_utenza_dto.dart';

class ApiHandler {
  final String baseUri = ApiConfig.baseUri;
  final AuthService _auth;
  final http.Client _client;

  ApiHandler(this._auth, {http.Client? client})
    : _client = client ?? http.Client();

  Future<LoginResponseDto>? _refreshFuture;

  static const Uuid _uuid = Uuid();
  String _generateIdempotencyKey() => _uuid.v4();

  Future<LoginResponseDto> _performRefresh() async {
    final refreshToken = await _auth.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      throw InvalidRefreshTokenException(
        message: 'Refresh token non disponibile',
      );
    }
    final uri = Uri.parse('$baseUri/auth/refresh');

    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'refreshToken': refreshToken}),
    );

    if (response.statusCode >= 200 && response.statusCode <= 299) {
      final jsonData = jsonDecode(response.body);
      final loginResponse = LoginResponseDto.fromJson(jsonData);

      await _auth.saveTokens(
        accessToken: loginResponse.accessToken,
        refreshToken: loginResponse.refreshToken,
      );
      return loginResponse;
    }

    if (response.statusCode == 401) {
      throw InvalidRefreshTokenException(
        message: 'Refresh fallito: ${response.body}',
      );
    }

    throw Exception('Refresh fallito: ${response.statusCode}');
  }

  Future<List<OutputUtenzaDto>> getUserData() async {
    List<OutputUtenzaDto> data = [];
    final uri = Uri.parse("$baseUri/utenze");
    try {
      final response = await http.get(
        uri,
        headers: <String, String>{
          'Content-type': 'application/json; charset=UTF-8',
        },
      );
      if (response.statusCode >= 200 && response.statusCode <= 299) {
        final List<dynamic> jsonData = json.decode(response.body);
        data = jsonData.map((json) => OutputUtenzaDto.fromJson(json)).toList();
      }
    } catch (e) {
      return data;
    }
    return data;
  }

  Future<LoginResponseDto> login(LoginDto creds) async {
    final uri = Uri.parse('$baseUri/auth/login');

    final response = await _client.post(
      uri,
      headers: {
        'Content-type': 'application/json; charset=UTF-8',
        'Idempotency-Key': _generateIdempotencyKey(),
      },
      body: json.encode(creds.toJson()),
    );

    if (response.statusCode >= 200 && response.statusCode <= 299) {
      final jsonData = jsonDecode(response.body);
      final loginResponse = LoginResponseDto.fromJson(jsonData);

      // //salvataggio dei token in memoria
      // await _auth.saveTokens(
      //   accessToken: loginResponse.accessToken,
      //   refreshToken: loginResponse.refreshToken,
      // );

      return loginResponse;
    }

    throw Exception("Login fallito: ${response.statusCode}");
  }

  Future<LoginResponseDto> refreshTokens() async {
    if (_refreshFuture != null) {
      return await _refreshFuture!;
    }
    final future = _performRefresh();
    _refreshFuture = future;

    try {
      return await future;
    } finally {
      if (identical(_refreshFuture, future)) {
        _refreshFuture = null;
      }
    }
  }

  Future<void> logOut() async {
    final refreshToken = await _auth.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      throw Exception("Token non trovato");
    }

    final uri = Uri.parse("$baseUri/auth/logout");

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refreshToken': refreshToken}),
    );

    // if (response.statusCode >= 200 && response.statusCode <= 299) {
    //   await _auth.deleteTokens();
    //   return;
    // }
    if (response.statusCode < 200 || response.statusCode > 299) {
      throw Exception('Refresh fallito: ${response.statusCode}');
    }
  }

  Future<http.Response> authorizedRequest({
    required String method,
    required String endpoint,
    Map<String, dynamic>? body,
    bool useIdempotencyKey = false,
    String? idempotencyKey,
  }) async {
    Future<http.Response> sendRequest(String token) async {
      final uri = Uri.parse('$baseUri/$endpoint');
      String? key = idempotencyKey;
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'Idempotency-Key': ?key,
      };

      switch (method.trim().toUpperCase()) {
        case 'GET':
          return await _client.get(uri, headers: headers);

        case 'POST':
          return await _client.post(
            uri,
            headers: headers,
            body: jsonEncode(body),
          );

        case 'PUT':
          return await _client.put(
            uri,
            headers: headers,
            body: jsonEncode(body),
          );

        case 'DELETE':
          return await _client.delete(uri, headers: headers);

        default:
          throw UnsupportedError('Metodo HTTP non supportato: $method');
      }
    }

    //se c'è annagghia accessToken dalla ram
    String? accessToken = _auth.accessToken;
    //controlla se c'è il refresh se non c'è l'access
    if (accessToken == null || accessToken.isEmpty) {
      final refreshToken = await _auth.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        throw Exception('Utente non autenticato');
      }
      //esegue il rinnovo e lo cafudda in ram
      final refreshResponse = await refreshTokens();

      accessToken = refreshResponse.accessToken;
    }
    final tokenUsed = accessToken;
    //ora che ha l'access (o già l'aveva in ram) cafudda una chiamata
    var response = await sendRequest(tokenUsed);

    if (response.statusCode == 401) {
      // final refreshToken = await _auth.getRefreshToken();
      // if (refreshToken == null || refreshToken.isEmpty) {
      //   throw Exception('Refresh token non disponibile');
      // }
      // final refreshResponse = await refreshTokens(refreshToken);

      final currentToken = _auth.accessToken;
      if (currentToken != null &&
          currentToken.isNotEmpty &&
          currentToken != tokenUsed) {
        accessToken = currentToken;
      } else {
        final refreshResponse = await refreshTokens();
        accessToken = refreshResponse.accessToken;
      }
      response = await sendRequest(accessToken);
    }

    return response;
  }
}
