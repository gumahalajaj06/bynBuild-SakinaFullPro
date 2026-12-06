class Surah {
  final int number;
  final String name;
  final String englishName;
  final String translation;
  final int ayahCount;
  final String revelationType;

  const Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.translation,
    required this.ayahCount,
    required this.revelationType,
  });

  factory Surah.fromJson(Map<String, dynamic> j) => Surah(
        number: j['number'] as int,
        name: j['name'] as String,
        englishName: j['englishName'] as String,
        translation: (j['englishNameTranslation'] ?? '') as String,
        ayahCount: j['numberOfAyahs'] as int,
        revelationType: (j['revelationType'] ?? '') as String,
      );

  String get typeAr => revelationType == 'Meccan' ? 'مكية' : 'مدنية';
}

class Ayah {
  final int numberInSurah;
  final String text;
  final int juz;
  final int page;
  const Ayah(this.numberInSurah, this.text, this.juz, this.page);

  factory Ayah.fromJson(Map<String, dynamic> j) => Ayah(
        j['numberInSurah'] as int,
        j['text'] as String,
        (j['juz'] ?? 0) as int,
        (j['page'] ?? 0) as int,
      );
}
