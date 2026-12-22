import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/football_match.dart';
import '../models/standing_row.dart';

class FootballApiService {
  static const String baseUrl = 'http://localhost:3000/api';

  static const Duration _timeout = Duration(seconds: 15);

  // Fetch fresh data and save it locally.
  // If the request fails, use the last saved data.
  Future<Map<String, dynamic>> _getJsonWithCache({
    required String endpoint,
    required String cacheKey,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');

      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw Exception('API error ${response.statusCode}: ${response.body}');
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid API response');
      }

      // Save the successful response for offline use.
      try {
        final preferences = await SharedPreferences.getInstance();
        await preferences.setString(cacheKey, response.body);
      } catch (cacheError) {
        // A cache failure should not prevent fresh data from loading.
      }

      return decoded;
    } catch (error) {
      // Try to load the previously saved response.
      final preferences = await SharedPreferences.getInstance();
      final cachedData = preferences.getString(cacheKey);

      if (cachedData != null) {
        final decoded = jsonDecode(cachedData);

        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      }

      // No cached data is available.
      rethrow;
    }
  }

  Future<List<FootballMatch>> getMatches() async {
    final data = await _getJsonWithCache(
      endpoint: '/matches',
      cacheKey: 'cached_matches',
    );

    final matches = data['matches'] as List? ?? [];

    return matches
        .map((item) => FootballMatch.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<StandingRow>> getStandings({
    String competitionCode = 'PL',
  }) async {
    final data = await _getJsonWithCache(
      endpoint: '/competitions/$competitionCode/standings',
      cacheKey: 'cached_standings_$competitionCode',
    );

    final standings = data['standings'] as List? ?? [];

    if (standings.isEmpty) return [];

    final table = standings.firstWhere(
      (item) => item['type'] == 'TOTAL',
      orElse: () => standings.first,
    );

    final rows = table['table'] as List? ?? [];

    return rows
        .map((item) => StandingRow.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
