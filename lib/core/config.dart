class Config {
  // Endpoint model di Railway.
  static const baseUrl = 'https://orange-classifier-api-production.up.railway.app';
  static const predictPath = '/predict';
  static const healthPath = '/health';

  // true = menggunakan hasil tiruan (tanpa server), hanya untuk menguji tampilan UI.
  static const useMock = false;

  static const maxImageBytes = 10 * 1024 * 1024; // 10 MB
  static const apiTimeout = Duration(seconds: 30);
  static const allowedExtensions = ['jpg', 'jpeg', 'png'];
}