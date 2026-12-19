/// Error dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  final String message;

  /// true kalau server tidak terjangkau (offline/timeout/5xx),
  /// sehingga aplikasi boleh beralih ke model lokal.
  final bool unreachable;

  const ApiException(this.message, {this.unreachable = false});

  @override
  String toString() => message;
}