// auto  : Penggunaan Cloud secara default jika terjangkau dan otomatis beralih ke model lokal jika tidak
// cloud : Pengujian hanya Cloud 
// local : Pengujian hanya model di perangkat 
enum ClassifierMode { auto, cloud, local }

class Config {
  static const baseUrl =
      'https://orange-classifier-api-production.up.railway.app';
  static const predictPath = '/predict';

  static const mode = ClassifierMode.auto;

  static const maxImageBytes = 10 * 1024 * 1024; // 10 MB (batas backend)
  static const cloudTimeout = Duration(seconds: 15);
  static const allowedExtensions = ['jpg', 'jpeg', 'png'];
}