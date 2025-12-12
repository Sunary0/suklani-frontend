import 'dart:convert';
import 'package:http/http.dart' as http;

class PromoService {
  // Ganti URL ini sesuai endpoint API promomu
  static const String baseUrl = 'http://10.0.2.2:8000/api/promos/';

  /// Ambil list URL gambar promo dari API
  static Future<List<String>> fetchPromoImages() async {
    try {
      final url = Uri.parse(baseUrl);
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        // Pastikan API mengembalikan list of objects { "image_url": "..." }
        return data.map<String>((item) => item['image_url'].toString()).toList();
      } else {
        throw Exception('Gagal mengambil promo. Status: ${response.statusCode}');
      }
    } catch (e) {
      // Jika error, bisa pakai dummy data sementara
      return [
        'https://via.placeholder.com/400x200?text=Promo+1',
        'https://via.placeholder.com/400x200?text=Promo+2',
        'https://via.placeholder.com/400x200?text=Promo+3',
      ];
    }
  }
}
