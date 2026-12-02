/// Exception dasar untuk penanganan error terstruktur di seluruh aplikasi.
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode, this.cause});

  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() {
    final code = statusCode != null ? ' (status $statusCode)' : '';
    return '$runtimeType$code: $message';
  }
}

/// Dilempar ketika kegagalan jaringan atau socket menghalangi koneksi ke server.
class NetworkException extends AppException {
  const NetworkException(super.message, {super.cause});
}

/// Dilempar ketika permintaan melebihi batas waktu tunggu yang ditentukan.
class TimeoutException extends AppException {
  const TimeoutException(super.message, {super.cause});
}

/// Dilempar ketika server mengembalikan kode status HTTP selain 2xx.
class ServerException extends AppException {
  const ServerException(
    super.message, {
    required super.statusCode,
    this.responseBody,
    super.cause,
  });

  final String? responseBody;
}

/// Dilempar ketika proses encoding request atau decoding payload respons gagal.
class ParseException extends AppException {
  const ParseException(super.message, {super.statusCode, super.cause});
}
