import 'package:flutter/foundation.dart';

import '../models/football_match.dart';
import '../services/football_api_service.dart';

class MatchesProvider extends ChangeNotifier {
  final FootballApiService _apiService = FootballApiService();

  List<FootballMatch> matches = [];

  bool isLoading = false;
  String? errorMessage;

  Future<void> fetchMatches() async {
    if (isLoading) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      matches = await _apiService.getMatches();
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
