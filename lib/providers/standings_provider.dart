import 'package:flutter/foundation.dart';

import '../models/standing_row.dart';
import '../services/football_api_service.dart';

class StandingsProvider extends ChangeNotifier {
  final FootballApiService _apiService = FootballApiService();

  List<StandingRow> standings = [];

  bool isLoading = false;
  String? errorMessage;

  String competitionCode = 'PL';

  Future<void> fetchStandings({String? code}) async {
    if (isLoading) return;

    if (code != null) competitionCode = code;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      standings = await _apiService.getStandings(
        competitionCode: competitionCode,
      );
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
