class OnlinePlayerProfile {
  final String uid;
  final String nickname;
  final int rating;
  final int wins;
  final int draws;
  final int losses;

  const OnlinePlayerProfile({
    required this.uid,
    required this.nickname,
    this.rating = 1200,
    this.wins = 0,
    this.draws = 0,
    this.losses = 0,
  });

  OnlinePlayerProfile copyWith({
    String? uid,
    String? nickname,
    int? rating,
    int? wins,
    int? draws,
    int? losses,
  }) {
    return OnlinePlayerProfile(
      uid: uid ?? this.uid,
      nickname: nickname ?? this.nickname,
      rating: rating ?? this.rating,
      wins: wins ?? this.wins,
      draws: draws ?? this.draws,
      losses: losses ?? this.losses,
    );
  }
}
