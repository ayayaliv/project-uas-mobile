// lib/config.dart
class Config {
  // Cukup ubah angka di sini jika IP laptop berubah
  static const String baseUrl = "http://192.168.110.191/kmerch_api/";

  static String buildImageUrl(String? fileName) {
    String base = baseUrl.replaceAll(RegExp(r'/$'), '');
    return "$base/uploads/${fileName ?? 'placeholder.png'}";
  }
}