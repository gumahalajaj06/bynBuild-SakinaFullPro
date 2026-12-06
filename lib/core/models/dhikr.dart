class Dhikr {
  final String id;
  final String category;
  final String text;
  final int count;
  final String source;
  final String? note;
  const Dhikr(this.id, this.category, this.text, this.count, this.source, [this.note]);
}

const adhkarCategories = {
  'morning_evening': 'الصباح والمساء',
  'after_prayer': 'بعد الصلاة',
  'sleep_wake': 'النوم والاستيقاظ',
  'food': 'الطعام',
  'daily': 'متفرقة',
};

/// Curated adhkar with cited sources. Verify against the original books
/// before expanding this list; do not add entries without a source.
const adhkarData = <Dhikr>[
  Dhikr('me1', 'morning_evening', 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 100,
      'صحيح مسلم (2692)', 'يقال صباحاً ومساءً.'),
  Dhikr(
      'me2',
      'morning_evening',
      'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      3,
      'سنن أبي داود (5088)، جامع الترمذي (3388)'),
  Dhikr('ap1', 'after_prayer', 'أَسْتَغْفِرُ اللَّهَ', 3, 'صحيح مسلم (591)'),
  Dhikr(
      'ap2',
      'after_prayer',
      'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
      1,
      'صحيح مسلم (591)'),
  Dhikr('ap3', 'after_prayer', 'سُبْحَانَ اللَّهِ', 33, 'صحيح مسلم (597)'),
  Dhikr('ap4', 'after_prayer', 'الْحَمْدُ لِلَّهِ', 33, 'صحيح مسلم (597)'),
  Dhikr('ap5', 'after_prayer', 'اللَّهُ أَكْبَرُ', 34, 'صحيح مسلم (597)'),
  Dhikr('sw1', 'sleep_wake', 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا', 1,
      'صحيح البخاري (6324)', 'عند النوم.'),
  Dhikr(
      'sw2',
      'sleep_wake',
      'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
      1,
      'صحيح البخاري (6312)',
      'عند الاستيقاظ.'),
  Dhikr(
      'fd1',
      'food',
      'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
      1,
      'سنن أبي داود (4023)، جامع الترمذي (3458)',
      'بعد الفراغ من الطعام.'),
  Dhikr('d1', 'daily', 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', 100,
      'أصل الفضل: صحيح مسلم (2702)'),
  Dhikr('d2', 'daily', 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ', 10,
      'فضل الصلاة على النبي ﷺ: صحيح مسلم (408)'),
];
