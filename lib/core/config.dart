enum ClassifierMode { mock, local, cloud }

class Config {
  /// Ganti dengan URL endpoint model di cloud (Cloud Run / API Gateway / dll).
  static const baseUrl = 'https://YOUR-CLOUD-ENDPOINT.example.com';
  static const predictPath = '/predict';

  /// local = model TFLite di HP, cloud = API Jonaldy, mock = hasil acak.
  static const mode = ClassifierMode.local;

  /// Kalau mode cloud gagal (offline/timeout), pakai model lokal.
  static const fallbackToLocal = true;

  static const maxImageBytes = 10 * 1024 * 1024; // 10 MB
  static const apiTimeout = Duration(seconds: 30);
  static const allowedExtensions = ['jpg', 'jpeg', 'png'];
}