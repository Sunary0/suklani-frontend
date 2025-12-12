import 'dart:convert';
import 'package:http/http.dart' as http;

class PromoService {
  static const String baseUrl = "http://10.0.2.2:8000/api"; // sesuaikan

  static Future<List<String>> fetchPromoImages() async {
    final response = await http.get(Uri.parse("$baseUrl/promos/"));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => e['image'] as String).toList();
    } else {
      throw Exception("Gagal load promo (${response.statusCode})");
    }
  }
}
