import 'dart:convert';

import 'package:dirba_test/domain/models/film.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static final String apiKey = dotenv.get('API_KEY');
  static const String baseUrl = 'www.omdbapi.com';

  static Future<Film> getFilmDetails(String filmId) async {
    final url = Uri.https(baseUrl, '', {'i': filmId, 'apikey': apiKey});

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['Response'] == 'True') {
        return Film.fromJson(data);
      }
      throw Exception(data['Error'] ?? 'Failed to fetch film details');
    }
    throw Exception('Server connection error');
  }

  static Future<List<Film>> getFilms(String query, {int page = 1}) async {
    if (query.isEmpty) return [];

    final url = Uri.https(baseUrl, '', {'s': query, 'apikey': apiKey, 'page': page.toString()});

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['Response'] == 'True' && data['Search'] != null) {
        final List<dynamic> searchList = data['Search'];

        return searchList.map((item) => Film.fromJson(item)).toList();
      }
    }
    return [];
  }
}
