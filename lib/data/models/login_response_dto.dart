import 'package:flutter_application_1/data/models/output_utenza_dto.dart';

class LoginResponseDto {
  final OutputUtenzaDto utenzaDto;
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;
  final DateTime refreshExpiresAt;
  final String message;

  const LoginResponseDto({
    required this.utenzaDto,
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.refreshExpiresAt,
    required this.message,
  });

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) {
    return LoginResponseDto(
      utenzaDto: OutputUtenzaDto.fromJson(json['utenza']),
      accessToken: json['accessToken'],
      refreshToken: json['refreshToken'],
      tokenType: json['tokenType'],
      expiresIn: json['expiresIn'],
      refreshExpiresAt: DateTime.parse(json['refreshExpiresAt']),
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'utenza': utenzaDto.toJson(),
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'tokenType': tokenType,
      'expiresIn': expiresIn,
      'refreshExpiresAt': refreshExpiresAt.toIso8601String(),
      'message': message,
    };
  }
}
