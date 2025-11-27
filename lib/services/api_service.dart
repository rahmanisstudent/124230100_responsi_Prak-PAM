import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/resto_item.dart';

class ApiService {
  final String _baseUrl = 'https://restaurant-api.dicoding.dev/';

  // Untuk mengatur Endpoint
  Future<List<RestoItem>> fetchItems(String endpoint) async {
    final response = await http.get(Uri.parse('$_baseUrl/$endpoint/'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      // Masukin semuanya ke dalam "results"
      List<dynamic> results = data['results']; 
      
      return results.map((json) => RestoItem.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat data dari $endpoint');
    }
  }
}