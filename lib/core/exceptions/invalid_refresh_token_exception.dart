class InvalidRefreshTokenException implements Exception {
  final String message;

  const InvalidRefreshTokenException({
    this.message = 'Refresh token non valido',
  });

  @override
  String toString() => message;
}
