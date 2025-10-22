import 'dart:convert';
import 'package:http/http.dart' as http;

class CricketService {
  static const String _apiKey = '362620bd-c378-476f-b6e5-2f9e6a4a46db';
  static const String _baseUrl = 'https://api.cricapi.com/v1/matches';

  /// Fetch upcoming cricket matches
  static Future<List<dynamic>> fetchUpcomingMatches({int offset = 0}) async {
    final url = Uri.parse('$_baseUrl?apikey=$_apiKey&offset=$offset');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data'] ?? [];
    } else {
      throw Exception('Failed to load cricket matches: ${response.body}');
    }
  }
}
