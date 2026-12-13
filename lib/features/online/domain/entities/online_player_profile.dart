class OnlinePlayerProfile {
  final String uid;
  final String nickname;
  final int rating;

  const OnlinePlayerProfile({
    required this.uid,
    required this.nickname,
    this.rating = 1200,
  });

  OnlinePlayerProfile copyWith({
    String? uid,
    String? nickname,
    int? rating,
  }) {
    return OnlinePlayerProfile(
      uid: uid ?? this.uid,
      nickname: nickname ?? this.nickname,
      rating: rating ?? this.rating,
    );
  }
}
