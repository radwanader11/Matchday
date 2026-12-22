class FootballMatch {
  final int id;
  final String homeTeam;
  final String awayTeam;
  final int? homeScore;
  final int? awayScore;
  final String status;
  final DateTime? utcDate;
  final String competition;

  FootballMatch({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    this.homeScore,
    this.awayScore,
    required this.status,
    this.utcDate,
    required this.competition,
  });

  factory FootballMatch.fromJson(Map<String, dynamic> json) {
    final score = json['score']?['fullTime'] ?? {};

    return FootballMatch(
      id: json['id'] ?? 0,
      homeTeam: json['homeTeam']?['name'] ?? 'Unknown',
      awayTeam: json['awayTeam']?['name'] ?? 'Unknown',
      homeScore: score['home'],
      awayScore: score['away'],
      status: json['status'] ?? 'SCHEDULED',
      utcDate: json['utcDate'] != null
          ? DateTime.tryParse(json['utcDate'])
          : null,
      competition: json['competition']?['name'] ?? 'Football',
    );
  }
}
