class TamilWord {
  final String tamil;
  final String transliteration;
  final String englishMeaning;
  final String exampleSentence;
  final String date;

  TamilWord({
    required this.tamil,
    required this.transliteration,
    required this.englishMeaning,
    required this.exampleSentence,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'tamil': tamil,
      'transliteration': transliteration,
      'englishMeaning': englishMeaning,
      'exampleSentence': exampleSentence,
      'date': date,
    };
  }

  factory TamilWord.fromMap(Map<String, dynamic> map) {
    return TamilWord(
      tamil: map['tamil'] ?? '',
      transliteration: map['transliteration'] ?? '',
      englishMeaning: map['englishMeaning'] ?? '',
      exampleSentence: map['exampleSentence'] ?? '',
      date: map['date'] ?? '',
    );
  }
}

