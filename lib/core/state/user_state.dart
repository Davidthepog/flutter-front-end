import 'package:flutter_application_1/core/exceptions/invalid_refresh_token_exception.dart';
import 'package:flutter_application_1/data/models/login_dto.dart';
import 'package:flutter_application_1/data/models/login_response_dto.dart';
import 'package:flutter_application_1/data/repositories/user_repository.dart';
import 'package:flutter_application_1/data/models/output_utenza_dto.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/data/services/api_handler.dart';
import 'package:flutter_application_1/data/services/auth_service.dart';

class UserState extends ChangeNotifier {
  final UserRepository _repository;
  final AuthService _auth;
  final ApiHandler _handler;

  UserState(this._repository, this._auth, this._handler);

  OutputUtenzaDto? get currentUser => _repository.currentUser;

  bool get isAuthed => _repository.hasUser;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void setUser(OutputUtenzaDto user) {
    _repository.setUser(user);
    notifyListeners();
  }

  void clearUser() {
    _repository.clearUser();
    notifyListeners();
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  //logica di autenticazione/refresh/logout integrate qui, per gestire universalmente utente + auth
  Future<LoginResponseDto> login(LoginDto creds) async {
    _isLoading = true;
    try {
      final response = await _handler.login(creds);

      await _auth.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      _repository.setUser(response.utenzaDto);
      return response;
    } catch (e) {
      throw Exception('Errore durante il login: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logOut() async {
    _isLoading = true;
    try {
      try {
        await _handler.logOut();
      } finally {
        await _auth.deleteTokens();
        _repository.clearUser();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> initialize() async {
    // final hasToken = await _auth.hasRefreshToken();
    //da inserire qui:
    try {
      final refreshToken = await _auth.getRefreshToken();
      //1: refresh dei token
      if (refreshToken != null && refreshToken.isNotEmpty) {
        final response = await _handler.refreshTokens(refreshToken);

        await _auth.saveTokens(
          accessToken: response.accessToken,
          refreshToken: response.refreshToken,
        );
        //2: popola repo
        _repository.setUser(response.utenzaDto);
        //3: dai l'ok al resto dell'app
        notifyListeners();
        return true;
      }
    } on InvalidRefreshTokenException {
      await logOut();
      return false;
    }

    return false;
  }
}
