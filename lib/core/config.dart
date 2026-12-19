class Config {
  /// Ganti dengan URL endpoint model di cloud (Cloud Run / API Gateway / dll).
  static const baseUrl = 'https://YOUR-CLOUD-ENDPOINT.example.com';
  static const predictPath = '/predict';

  /// true = pakai hasil tiruan (tanpa server). Ubah ke false saat API Jonaldy siap.
  static const useMock = true;

  static const maxImageBytes = 10 * 1024 * 1024; // 10 MB
  static const apiTimeout = Duration(seconds: 30);
  static const allowedExtensions = ['jpg', 'jpeg', 'png'];
}