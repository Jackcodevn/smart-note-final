import 'package:supabase_flutter/supabase_flutter.dart';

/// An error whose message can be shown to the user as-is.
class AppException implements Exception {
  AppException(this.message);
  final String message;
  @override
  String toString() => message;
}

bool isNetworkError(Object e) {
  final s = e.toString();
  return s.contains('SocketException') ||
      s.contains('Failed host lookup') ||
      s.contains('ClientException') ||
      s.contains('XMLHttpRequest') ||
      s.contains('Connection refused') ||
      s.contains('Connection closed') ||
      s.contains('Network is unreachable') ||
      s.contains('TimeoutException') ||
      s.contains('Failed to fetch');
}

String friendlyError(Object e) {
  if (e is AppException) return e.message;
  if (isNetworkError(e)) {
    return 'No connection to the server. Please check your internet connection.';
  }
  if (e is AuthException) {
    if (e.message.toLowerCase().contains('invalid login credentials')) {
      return 'Incorrect email or password.';
    }
    return e.message;
  }
  if (e is PostgrestException) return e.message;
  if (e is StorageException) return e.message;
  if (e is FunctionException) {
    final d = e.details;
    if (d is Map && d['error'] != null) return d['error'].toString();
    return 'The server function failed (${e.status}).';
  }
  return 'Something went wrong. Please try again.';
}
