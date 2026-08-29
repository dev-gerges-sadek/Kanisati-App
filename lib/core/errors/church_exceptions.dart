class ChurchDataException implements Exception {
  final String message;
  final Object? cause;
  ChurchDataException(this.message, [this.cause]);
  @override
  String toString() => message;
}

class NoNetworkException extends ChurchDataException {
  NoNetworkException([super.msg = 'no_network']);
}

class BackendUnavailableException extends ChurchDataException {
  BackendUnavailableException([super.msg = 'backend_unavailable', super.cause]);
}
