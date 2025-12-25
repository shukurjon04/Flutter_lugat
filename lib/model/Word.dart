class Word {
  final int id;
  final String uzbek;
  final String english;

  Word({
    required this.id,
    required this.uzbek,
    required this.english
  });

  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      id: json['id'] as int,
      uzbek: json['uzbek'] as String,
      english: json['english'] as String,
    );
  }

}