import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProgressService.instance.init();
  runApp(const ArnoobElFaseehApp());
}

class ArnoobElFaseehApp extends StatelessWidget {
  const ArnoobElFaseehApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'أرنوب الفصيح',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E9E76)),
        scaffoldBackgroundColor: const Color(0xFFFFFBF3),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const HomeScreen(),
    );
  }
}

class LetterExample {
  final String label;
  final String display;
  final String word;
  final String emoji;

  const LetterExample({
    required this.label,
    required this.display,
    required this.word,
    required this.emoji,
  });
}

class QuizOption {
  final String word;
  final String emoji;
  final bool isCorrect;

  const QuizOption({
    required this.word,
    required this.emoji,
    required this.isCorrect,
  });
}

class LetterStation {
  final int number;
  final String letter;
  final String name;
  final String title;
  final String valueTitle;
  final String storyText;
  final String interactiveQuestion;
  final String parentTip;
  final bool isFree;
  final List<LetterExample> forms;
  final List<LetterExample> harakat;
  final List<LetterExample> madds;
  final List<QuizOption> quizOptions;
  final String? videoPlaceholderNote;

  const LetterStation({
    required this.number,
    required this.letter,
    required this.name,
    required this.title,
    required this.valueTitle,
    required this.storyText,
    required this.interactiveQuestion,
    required this.parentTip,
    required this.isFree,
    required this.forms,
    required this.harakat,
    required this.madds,
    required this.quizOptions,
    this.videoPlaceholderNote,
  });
}

class ExtraCardItem {
  final String word;
  final String emoji;
  final String category;
  final int colorValue;

  const ExtraCardItem({
    required this.word,
    required this.emoji,
    required this.category,
    required this.colorValue,
  });
}

class SafePlaylistItem {
  final String title;
  final String subtitle;
  final String ageRange;
  final String emoji;
  final String playlistUrl;

  const SafePlaylistItem({
    required this.title,
    required this.subtitle,
    required this.ageRange,
    required this.emoji,
    required this.playlistUrl,
  });
}

class ProgressService {
  ProgressService._();
  static final ProgressService instance = ProgressService._();

  static const String _keyCompleted = 'arnoob_completed_stations';
  static const String _keyQuizDone = 'arnoob_quiz_done';
  static const String _keyTraceDone = 'arnoob_trace_done';
  static const String _keySubscribed = 'arnoob_is_subscribed';
  static const String _keyStars = 'arnoob_total_stars';
  static const String _keyDailyMinutes = 'arnoob_daily_minutes';

  static const String demoActivationCode = 'ARNOOB2026';

  late SharedPreferences _prefs;

  Set<int> completedStations = {};
  Set<int> quizDoneStations = {};
  Set<int> traceDoneStations = {};
  bool isSubscribed = false;
  int totalStars = 0;
  int dailyLimitMinutes = 15;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    completedStations = (_prefs.getStringList(_keyCompleted) ?? [])
        .map((e) => int.tryParse(e) ?? 0)
        .where((e) => e > 0)
        .toSet();
    quizDoneStations = (_prefs.getStringList(_keyQuizDone) ?? [])
        .map((e) => int.tryParse(e) ?? 0)
        .where((e) => e > 0)
        .toSet();
    traceDoneStations = (_prefs.getStringList(_keyTraceDone) ?? [])
        .map((e) => int.tryParse(e) ?? 0)
        .where((e) => e > 0)
        .toSet();
    isSubscribed = _prefs.getBool(_keySubscribed) ?? false;
    totalStars = _prefs.getInt(_keyStars) ?? 0;
    dailyLimitMinutes = _prefs.getInt(_keyDailyMinutes) ?? 15;
  }

  bool isStationUnlocked(LetterStation station) {
    if (station.number == 1) return true;
    final bool allowedByPlan = station.isFree || isSubscribed;
    if (!allowedByPlan) return false;
    return completedStations.contains(station.number - 1);
  }

  Future<void> markQuizDone(int stationNumber) async {
    if (!quizDoneStations.contains(stationNumber)) {
      quizDoneStations.add(stationNumber);
      totalStars += 2;
      await _persist();
    }
  }

  Future<void> markTraceDone(int stationNumber) async {
    if (!traceDoneStations.contains(stationNumber)) {
      traceDoneStations.add(stationNumber);
      totalStars += 1;
      await _persist();
    }
  }

  Future<void> markStationCompleted(int stationNumber) async {
    if (!completedStations.contains(stationNumber)) {
      completedStations.add(stationNumber);
      totalStars += 3;
      await _persist();
    }
  }

  Future<bool> activateWithCode(String rawCode) async {
    final normalized = rawCode.trim().toUpperCase();
    if (normalized == demoActivationCode) {
      isSubscribed = true;
      await _persist();
      return true;
    }
    return false;
  }

  Future<void> setDailyLimit(int minutes) async {
    dailyLimitMinutes = minutes;
    await _persist();
  }

  Future<void> resetProgress() async {
    completedStations.clear();
    quizDoneStations.clear();
    traceDoneStations.clear();
    totalStars = 0;
    await _persist();
  }

  Future<void> _persist() async {
    await _prefs.setStringList(
      _keyCompleted,
      completedStations.map((e) => e.toString()).toList(),
    );
    await _prefs.setStringList(
      _keyQuizDone,
      quizDoneStations.map((e) => e.toString()).toList(),
    );
    await _prefs.setStringList(
      _keyTraceDone,
      traceDoneStations.map((e) => e.toString()).toList(),
    );
    await _prefs.setBool(_keySubscribed, isSubscribed);
    await _prefs.setInt(_keyStars, totalStars);
    await _prefs.setInt(_keyDailyMinutes, dailyLimitMinutes);
  }
}

const List<LetterStation> kLetterStations = [
  LetterStation(
    number: 1,
    letter: 'أ',
    name: 'حَرْفُ الأَلِفِ',
    title: 'أَيْنَ اخْتَفَى أَنَانَاسُ أَرْنُوبٍ؟',
    valueTitle: 'الأَمَانَةُ وَحُبُّ الصَّدِيقِ',
    storyText:
        'حَزِنَ أَرْنُوبٌ؛ فَقَدِ اخْتَفَى الأَنَانَاسُ الَّذِي أَعَدَّهُ لِصَدِيقِهِ! بَحَثَ خَلْفَ الشَّجَرَةِ فَوَجَدَ أَسَدًا لَطِيفًا يَبْتَسِمُ. '
        'ثُمَّ نَظَرَ إِلَى الصُّنْدُوقِ فَرَأَى أُذُنَيْنِ طَوِيلَتَيْنِ تَتَحَرَّكَانِ! نَعَمْ، إِنَّهُ أَخُوهُ الأَرْنَبُ الصَّغِيرُ يَأْكُلُ جَزَرَةً بِجَانِبِ الأَنَانَاسِ! '
        'فَرِحَ أَرْنُوبٌ وَشَكَرَ اللهَ.',
    interactiveQuestion: 'أَيُّ صُورَةٍ تَبْدَأُ بِحَرْفِ الأَلِفِ: الكُرَةُ أَمِ الأَرْنَبُ؟',
    parentTip:
        'اقْرَؤُوا القِصَّةَ بِصَوْتٍ مَرِحٍ، وَانْتَظِرُوا ثَانِيَتَيْنِ بَعْدَ السُّؤَالِ لِيُجِيبَ الطِّفْلُ بِنَفْسِهِ.',
    isFree: true,
    videoPlaceholderNote: 'مَكَانُ فِيدِيُو الحَلْقَةِ الأُولَى (ARNOOB_EP01_16x9.mp4)',
    forms: [
      LetterExample(label: 'مُنْفَصِل', display: 'أ', word: 'أَرْنَبٌ', emoji: '🐰'),
      LetterExample(label: 'أَوَّلُ الكَلِمَة', display: 'أَ', word: 'أَسَدٌ', emoji: '🦁'),
      LetterExample(label: 'وَسَطُ الكَلِمَة', display: 'ـأ', word: 'فَأْرٌ', emoji: '🐭'),
      LetterExample(label: 'آخِرُ الكَلِمَة', display: 'ـأ', word: 'مَلْجَأٌ', emoji: '🏠'),
    ],
    harakat: [
      LetterExample(label: 'فَتْحَة', display: 'أَ', word: 'أَسَدٌ', emoji: '🦁'),
      LetterExample(label: 'ضَمَّة', display: 'أُ', word: 'أُذُنٌ', emoji: '👂'),
      LetterExample(label: 'كَسْرَة', display: 'إِ', word: 'إِبْرَةٌ', emoji: '🪡'),
      LetterExample(label: 'سُكُون', display: 'أْ', word: 'رَأْسٌ', emoji: '🗣️'),
    ],
    madds: [
      LetterExample(label: 'مَدُّ الأَلِف', display: 'آ', word: 'آيَةٌ', emoji: '📖'),
      LetterExample(label: 'مَدُّ الوَاو', display: 'أُو', word: 'أُولَى', emoji: '🥇'),
      LetterExample(label: 'مَدُّ اليَاء', display: 'إِي', word: 'إِيمَانٌ', emoji: '✨'),
    ],
    quizOptions: [
      QuizOption(word: 'أَرْنَبٌ', emoji: '🐰', isCorrect: true),
      QuizOption(word: 'كُرَةٌ', emoji: '⚽', isCorrect: false),
      QuizOption(word: 'أَسَدٌ', emoji: '🦁', isCorrect: true),
      QuizOption(word: 'بَيْتٌ', emoji: '🏠', isCorrect: false),
      QuizOption(word: 'أَنَانَاسٌ', emoji: '🍍', isCorrect: true),
      QuizOption(word: 'شَمْسٌ', emoji: '☀️', isCorrect: false),
    ],
  ),
  LetterStation(
    number: 2,
    letter: 'ب',
    name: 'حَرْفُ البَاءِ',
    title: 'بَطَّةُ البُحَيْرَةِ الهَادِئَةِ',
    valueTitle: 'الرِّفْقُ بِالحَيَوَانِ وَالبَسْمَلَةُ',
    storyText:
        'ذَهَبَ أَرْنُوبٌ مَعَ أُسْرَتِهِ إِلَى بُحَيْرَةٍ هَادِئَةٍ قُرْبَ البَيْتِ. رَأَى بَطَّةً صَغِيرَةً تَسْبَحُ وَسَطَ المَاءِ '
        'وَمَعَهَا بُرْتُقَالَةٌ طَفَتْ فَوْقَ السَّطْحِ! أَعْطَى أَرْنُوبٌ البَطَّةَ حَبًّا وَقَالَ: «بِسْمِ اللهِ»، فَفَرِحَتِ البَطَّةُ!',
    interactiveQuestion: 'مَا الكَلِمَةُ الَّتِي نَقُولُهَا قَبْلَ الطَّعَامِ وَالأَعْمَالِ؟ (بِسْمِ اللهِ)',
    parentTip: 'ذَكِّرُوا الطِّفْلَ أَنَّ نُقْطَةَ حَرْفِ البَاءِ تَكُونُ تَحْتَ الطَّبَقِ مِثْلَ قَطْرَةِ مَاءٍ.',
    isFree: true,
    forms: [
      LetterExample(label: 'مُنْفَصِل', display: 'ب', word: 'بَابٌ', emoji: '🚪'),
      LetterExample(label: 'أَوَّلُ الكَلِمَة', display: 'بـ', word: 'بَطَّةٌ', emoji: '🦆'),
      LetterExample(label: 'وَسَطُ الكَلِمَة', display: 'ـبـ', word: 'خُبْزٌ', emoji: '🍞'),
      LetterExample(label: 'آخِرُ الكَلِمَة', display: 'ـب', word: 'قَلْبٌ', emoji: '❤️'),
    ],
    harakat: [
      LetterExample(label: 'فَتْحَة', display: 'بَ', word: 'بَطَّةٌ', emoji: '🦆'),
      LetterExample(label: 'ضَمَّة', display: 'بُ', word: 'بُرْتُقَالٌ', emoji: '🍊'),
      LetterExample(label: 'كَسْرَة', display: 'بِ', word: 'بِنْتٌ', emoji: '👧'),
      LetterExample(label: 'سُكُون', display: 'بْ', word: 'خُبْزٌ', emoji: '🍞'),
    ],
    madds: [
      LetterExample(label: 'مَدُّ الأَلِف', display: 'بَا', word: 'بَابٌ', emoji: '🚪'),
      LetterExample(label: 'مَدُّ الوَاو', display: 'بُو', word: 'بُومَةٌ', emoji: '🦉'),
      LetterExample(label: 'مَدُّ اليَاء', display: 'بِي', word: 'طَبِيبٌ', emoji: '🩺'),
    ],
    quizOptions: [
      QuizOption(word: 'بَطَّةٌ', emoji: '🦆', isCorrect: true),
      QuizOption(word: 'سَمَكَةٌ', emoji: '🐟', isCorrect: false),
      QuizOption(word: 'بَيْتٌ', emoji: '🏠', isCorrect: true),
      QuizOption(word: 'قَلَمٌ', emoji: '✏️', isCorrect: false),
      QuizOption(word: 'بُرْتُقَالٌ', emoji: '🍊', isCorrect: true),
      QuizOption(word: 'نَجْمَةٌ', emoji: '⭐', isCorrect: false),
    ],
  ),
  LetterStation(
    number: 3,
    letter: 'ت',
    name: 'حَرْفُ التَّاءِ',
    title: 'تُفَّاحَةُ الصِّدْقِ',
    valueTitle: 'قَوْلُ الصِّدْقِ وَالشُّكْرُ',
    storyText:
        'قَطَفَ أَرْنُوبٌ تُفَّاحَةً حَمْرَاءَ وَتِينَةً حُلْوَةً، ثُمَّ وَجَدَ تِمْسَاحًا لُعْبَةً تَحْتَ الشَّجَرَةِ! '
        'سَأَلَتْهُ أُمُّهُ: «هَلْ أَخَذْتَ تَمْرًا أَيْضًا؟» قَالَ بِصِدْقٍ: «لَا يَا أُمِّي، أَخَذْتُ تُفَّاحَةً وَتِينَةً فَقَطْ». فَابْتَسَمَتْ أُمُّهُ!',
    interactiveQuestion: 'كَمْ نُقْطَةً فَوْقَ حَرْفِ التَّاءِ يَا بَطَلُ؟',
    parentTip: 'تَدَرَّبُوا عَلَى التَّمْيِيزِ بَيْنَ نُقْطَةِ البَاءِ (تَحْت) وَنُقْطَتَيِ التَّاءِ (فَوْق).',
    isFree: false,
    forms: [
      LetterExample(label: 'مُنْفَصِل', display: 'ت', word: 'تُوتٌ', emoji: '🫐'),
      LetterExample(label: 'أَوَّلُ الكَلِمَة', display: 'تـ', word: 'تُفَّاحٌ', emoji: '🍎'),
      LetterExample(label: 'وَسَطُ الكَلِمَة', display: 'ـتـ', word: 'كِتَابٌ', emoji: '📖'),
      LetterExample(label: 'آخِرُ الكَلِمَة', display: 'ـت', word: 'بَيْتٌ', emoji: '🏠'),
    ],
    harakat: [
      LetterExample(label: 'فَتْحَة', display: 'تَ', word: 'تَاجٌ', emoji: '👑'),
      LetterExample(label: 'ضَمَّة', display: 'تُ', word: 'تُفَّاحٌ', emoji: '🍎'),
      LetterExample(label: 'كَسْرَة', display: 'تِ', word: 'تِمْسَاحٌ', emoji: '🐊'),
      LetterExample(label: 'سُكُون', display: 'تْ', word: 'مَتْجَرٌ', emoji: '🏪'),
    ],
    madds: [
      LetterExample(label: 'مَدُّ الأَلِف', display: 'تَا', word: 'تَاجٌ', emoji: '👑'),
      LetterExample(label: 'مَدُّ الوَاو', display: 'تُو', word: 'تُوتٌ', emoji: '🫐'),
      LetterExample(label: 'مَدُّ اليَاء', display: 'تِي', word: 'تِينٌ', emoji: '🌿'),
    ],
    quizOptions: [
      QuizOption(word: 'تُفَّاحٌ', emoji: '🍎', isCorrect: true),
      QuizOption(word: 'قَمَرٌ', emoji: '🌙', isCorrect: false),
      QuizOption(word: 'تِمْسَاحٌ', emoji: '🐊', isCorrect: true),
      QuizOption(word: 'زَهْرَةٌ', emoji: '🌸', isCorrect: false),
      QuizOption(word: 'تَاجٌ', emoji: '👑', isCorrect: true),
      QuizOption(word: 'كِتَابٌ', emoji: '📖', isCorrect: false),
    ],
  ),
  LetterStation(
    number: 4,
    letter: 'ث',
    name: 'حَرْفُ الثَّاءِ',
    title: 'الثَّعْلَبُ الَّذِي تَعَلَّمَ الِاسْتِئْذَانَ',
    valueTitle: 'أَدَبُ الِاسْتِئْذَانِ',
    storyText:
        'مَرَّ ثَعْلَبٌ صَغِيرٌ بِحَقْلٍ فِيهِ ثُومٌ وَثَمَرٌ لَذِيذٌ. فَكَّرَ الثَّعْلَبُ: «أَسْتَأْذِنُ صَاحِبَ الحَقْلِ أَوَّلًا!». '
        'قَالَ لَهُ: «هَلْ آخُذُ ثَمَرَةً؟» فَفَرِحَ المُزَارِعُ وَأَعْطَاهُ ثَلَاثَ ثَمَرَاتٍ وَثَلْجًا بَارِدًا!',
    interactiveQuestion: 'لَا تَنْسَوْا إِخْرَاجَ طَرَفِ اللِّسَانِ قَلِيلًا عِنْدَ نُطْقِ (ثـ)! جَرِّبُوا: ثَعْلَبٌ!',
    parentTip:
        'انْطِقُوا الثَّاءَ بِإِخْرَاجِ طَرَفِ اللِّسَانِ قَلِيلًا مَعَ أَطْرَافِ الثَّنَايَا العُلْيَا لِئَلَّا تَخْتَلِطَ بِالسِّينِ.',
    isFree: false,
    forms: [
      LetterExample(label: 'مُنْفَصِل', display: 'ث', word: 'أَثَاثٌ', emoji: '🛋️'),
      LetterExample(label: 'أَوَّلُ الكَلِمَة', display: 'ثـ', word: 'ثَعْلَبٌ', emoji: '🦊'),
      LetterExample(label: 'وَسَطُ الكَلِمَة', display: 'ـثـ', word: 'كُمَّثْرَى', emoji: '🍐'),
      LetterExample(label: 'آخِرُ الكَلِمَة', display: 'ـث', word: 'مُثَلَّثٌ', emoji: '🔺'),
    ],
    harakat: [
      LetterExample(label: 'فَتْحَة', display: 'ثَ', word: 'ثَعْلَبٌ', emoji: '🦊'),
      LetterExample(label: 'ضَمَّة', display: 'ثُ', word: 'ثُعْبَانٌ', emoji: '🐍'),
      LetterExample(label: 'كَسْرَة', display: 'ثِ', word: 'ثِيَابٌ', emoji: '👕'),
      LetterExample(label: 'سُكُون', display: 'ثْ', word: 'كُمَّثْرَى', emoji: '🍐'),
    ],
    madds: [
      LetterExample(label: 'مَدُّ الأَلِف', display: 'ثَا', word: 'أَثَاثٌ', emoji: '🛋️'),
      LetterExample(label: 'مَدُّ الوَاو', display: 'ثُو', word: 'ثُومٌ', emoji: '🧄'),
      LetterExample(label: 'مَدُّ اليَاء', display: 'ثِي', word: 'كَثِيرٌ', emoji: '🌟'),
    ],
    quizOptions: [
      QuizOption(word: 'ثَعْلَبٌ', emoji: '🦊', isCorrect: true),
      QuizOption(word: 'سَيَّارَةٌ', emoji: '🚗', isCorrect: false),
      QuizOption(word: 'ثُومٌ', emoji: '🧄', isCorrect: true),
      QuizOption(word: 'وَرْدَةٌ', emoji: '🌹', isCorrect: false),
      QuizOption(word: 'ثَلْجٌ', emoji: '❄️', isCorrect: true),
      QuizOption(word: 'عَسَلٌ', emoji: '🍯', isCorrect: false),
    ],
  ),
  LetterStation(
    number: 5,
    letter: 'ج',
    name: 'حَرْفُ الجِيمِ',
    title: 'جَمَلُ الصَّحْرَاءِ الصَّبُورُ',
    valueTitle: 'الصَّبْرُ وَتَأَمُّلُ خَلْقِ اللهِ',
    storyText:
        'سَافَرَ أَرْنُوبٌ فِي رِحْلَةٍ فَرَأَى جَمَلًا يَمْشِي بِصَبْرٍ قُرْبَ الجَبَلِ، وَأَكَلَ جَزَرًا وَجُبْنًا مَعَ جَدِّهِ. '
        'قَالَ الجَدُّ: «انْظُرْ كَيْفَ خَلَقَ اللهُ الجَمَلَ قَوِيًّا وَصَبُورًا!» رَدَّدَ أَرْنُوبٌ: «سُبْحَانَ اللهِ!»',
    interactiveQuestion: 'أَيْنَ تَكُونُ نُقْطَةُ حَرْفِ الجِيمِ؟ (فِي بَطْنِهِ!)',
    parentTip: 'ارْبِطُوا الجِيمَ بِالحِفْظِ البَصَرِيِّ: نُقْطَتُهَا فِي البَطْنِ كَأَنَّهَا حَبَّةُ جَوْزٍ.',
    isFree: false,
    forms: [
      LetterExample(label: 'مُنْفَصِل', display: 'ج', word: 'تَاجٌ', emoji: '👑'),
      LetterExample(label: 'أَوَّلُ الكَلِمَة', display: 'جـ', word: 'جَمَلٌ', emoji: '🐪'),
      LetterExample(label: 'وَسَطُ الكَلِمَة', display: 'ـجـ', word: 'شَجَرَةٌ', emoji: '🌳'),
      LetterExample(label: 'آخِرُ الكَلِمَة', display: 'ـج', word: 'ثَلْجٌ', emoji: '❄️'),
    ],
    harakat: [
      LetterExample(label: 'فَتْحَة', display: 'جَ', word: 'جَمَلٌ', emoji: '🐪'),
      LetterExample(label: 'ضَمَّة', display: 'جُ', word: 'جُبْنٌ', emoji: '🧀'),
      LetterExample(label: 'كَسْرَة', display: 'جِ', word: 'جِسْرٌ', emoji: '🌉'),
      LetterExample(label: 'سُكُون', display: 'جْ', word: 'نَجْمَةٌ', emoji: '⭐'),
    ],
    madds: [
      LetterExample(label: 'مَدُّ الأَلِف', display: 'جَا', word: 'دَجَاجٌ', emoji: '🐔'),
      LetterExample(label: 'مَدُّ الوَاو', display: 'جُو', word: 'نُجُومٌ', emoji: '🌟'),
      LetterExample(label: 'مَدُّ اليَاء', display: 'جِي', word: 'جِيرَانٌ', emoji: '🏘️'),
    ],
    quizOptions: [
      QuizOption(word: 'جَمَلٌ', emoji: '🐪', isCorrect: true),
      QuizOption(word: 'سَحَابَةٌ', emoji: '☁️', isCorrect: false),
      QuizOption(word: 'جَزَرٌ', emoji: '🥕', isCorrect: true),
      QuizOption(word: 'دِيكٌ', emoji: '🐓', isCorrect: false),
      QuizOption(word: 'جُبْنٌ', emoji: '🧀', isCorrect: true),
      QuizOption(word: 'فِيلٌ', emoji: '🐘', isCorrect: false),
    ],
  ),
  LetterStation(
    number: 6,
    letter: 'ح',
    name: 'حَرْفُ الحَاءِ',
    title: 'حَمَامَةُ السَّلَامِ وَالحَمْدُ',
    valueTitle: 'قَوْلُ «الحَمْدُ لِلَّهِ»',
    storyText:
        'أَطْعَمَ أَرْنُوبٌ حَمَامَةً صَغِيرَةً وَشَرِبَ الحَلِيبَ فِي الحَدِيقَةِ، ثُمَّ رَأَى حِصَانًا يَجْرِي وَحُوتًا لُعْبَةً قُرْبَ المَاءِ! '
        'قَالَ أَرْنُوبٌ: «الحَمْدُ لِلَّهِ عَلَى نِعَمِهِ الكَثِيرَةِ!»',
    interactiveQuestion: 'هَلْ لِحَرْفِ الحَاءِ أَيُّ نُقْطَةٍ؟',
    parentTip: 'قَارِنُوا بَيْنَ الحُرُوفِ الإِخْوَةِ: الجِيمُ (نُقْطَةٌ فِي بَطْنِهِ)، وَالحَاءُ (بِلَا نُقْطَة).',
    isFree: false,
    forms: [
      LetterExample(label: 'مُنْفَصِل', display: 'ح', word: 'تُفَّاحٌ', emoji: '🍎'),
      LetterExample(label: 'أَوَّلُ الكَلِمَة', display: 'حـ', word: 'حِصَانٌ', emoji: '🐎'),
      LetterExample(label: 'وَسَطُ الكَلِمَة', display: 'ـحـ', word: 'بَحْرٌ', emoji: '🌊'),
      LetterExample(label: 'آخِرُ الكَلِمَة', display: 'ـح', word: 'قَمْحٌ', emoji: '🌾'),
    ],
    harakat: [
      LetterExample(label: 'فَتْحَة', display: 'حَ', word: 'حَمَامَةٌ', emoji: '🕊️'),
      LetterExample(label: 'ضَمَّة', display: 'حُ', word: 'حُوتٌ', emoji: '🐋'),
      LetterExample(label: 'كَسْرَة', display: 'حِ', word: 'حِصَانٌ', emoji: '🐎'),
      LetterExample(label: 'سُكُون', display: 'حْ', word: 'بَحْرٌ', emoji: '🌊'),
    ],
    madds: [
      LetterExample(label: 'مَدُّ الأَلِف', display: 'حَا', word: 'حَافِلَةٌ', emoji: '🚌'),
      LetterExample(label: 'مَدُّ الوَاو', display: 'حُو', word: 'حُوتٌ', emoji: '🐋'),
      LetterExample(label: 'مَدُّ اليَاء', display: 'حِي', word: 'صَحِيحٌ', emoji: '✅'),
    ],
    quizOptions: [
      QuizOption(word: 'حِصَانٌ', emoji: '🐎', isCorrect: true),
      QuizOption(word: 'مَوْزٌ', emoji: '🍌', isCorrect: false),
      QuizOption(word: 'حَلِيبٌ', emoji: '🥛', isCorrect: true),
      QuizOption(word: 'كُرْسِيٌّ', emoji: '🪑', isCorrect: false),
      QuizOption(word: 'حُوتٌ', emoji: '🐋', isCorrect: true),
      QuizOption(word: 'طَائِرَةٌ', emoji: '✈️', isCorrect: false),
    ],
  ),
  LetterStation(
    number: 7,
    letter: 'خ',
    name: 'حَرْفُ الخَاءِ',
    title: 'خَرُوفُ العِيدِ وَالخُبْزُ السَّاخِنُ',
    valueTitle: 'الكَرَمُ وَمُشَارَكَةُ الطَّعَامِ',
    storyText:
        'قَدَّمَ أَرْنُوبٌ الخُبْزَ السَّاخِنَ وَالخِيَارَ وَالخَوْخَ عَلَى مَائِدَةِ الغَدَاءِ! '
        'وَفِي الحَدِيقَةِ رَأَى خَرُوفًا صَغِيرًا يَأْكُلُ العُشْبَ الأَخْضَرَ. قَالَتْ جَدَّتُهُ: «يُحِبُّ اللهُ الكَرِيمَ!»',
    interactiveQuestion: 'أَيْنَ تَقَعُ نُقْطَةُ الخَاءِ؟ (فَوْقَ رَأْسِهِ!)',
    parentTip: 'أَكْمِلُوا سِلْسِلَةَ الإِخْوَةِ الثَّلَاثَةِ مَعَ الطِّفْلِ: جِيمٌ (فِي بَطْنِهِ)، حَاءٌ (بِلَا نُقْطَة)، خَاءٌ (فَوْقَ رَأْسِهِ).',
    isFree: false,
    forms: [
      LetterExample(label: 'مُنْفَصِل', display: 'خ', word: 'خَوْخٌ', emoji: '🍑'),
      LetterExample(label: 'أَوَّلُ الكَلِمَة', display: 'خـ', word: 'خُبْزٌ', emoji: '🍞'),
      LetterExample(label: 'وَسَطُ الكَلِمَة', display: 'ـخـ', word: 'نَخْلَةٌ', emoji: '🌴'),
      LetterExample(label: 'آخِرُ الكَلِمَة', display: 'ـخ', word: 'بِطِّيخٌ', emoji: '🍉'),
    ],
    harakat: [
      LetterExample(label: 'فَتْحَة', display: 'خَ', word: 'خَرُوفٌ', emoji: '🐑'),
      LetterExample(label: 'ضَمَّة', display: 'خُ', word: 'خُبْزٌ', emoji: '🍞'),
      LetterExample(label: 'كَسْرَة', display: 'خِ', word: 'خِيَارٌ', emoji: '🥒'),
      LetterExample(label: 'سُكُون', display: 'خْ', word: 'نَخْلَةٌ', emoji: '🌴'),
    ],
    madds: [
      LetterExample(label: 'مَدُّ الأَلِف', display: 'خَا', word: 'خَاتَمٌ', emoji: '💍'),
      LetterExample(label: 'مَدُّ الوَاو', display: 'خُو', word: 'صُخُورٌ', emoji: '🪨'),
      LetterExample(label: 'مَدُّ اليَاء', display: 'خِي', word: 'نَخِيلٌ', emoji: '🌴'),
    ],
    quizOptions: [
      QuizOption(word: 'خَرُوفٌ', emoji: '🐑', isCorrect: true),
      QuizOption(word: 'وَرَقَةٌ', emoji: '📄', isCorrect: false),
      QuizOption(word: 'خُبْزٌ', emoji: '🍞', isCorrect: true),
      QuizOption(word: 'هَاتِفٌ', emoji: '📱', isCorrect: false),
      QuizOption(word: 'خِيَارٌ', emoji: '🥒', isCorrect: true),
      QuizOption(word: 'لَيْمُونٌ', emoji: '🍋', isCorrect: false),
    ],
  ),
  LetterStation(
    number: 8,
    letter: 'د',
    name: 'حَرْفُ الدَّالِ',
    title: 'دَرَّاجَةُ أَرْنُوبٍ وَالدُّعَاءُ',
    valueTitle: 'دُعَاءُ الرُّكُوبِ وَطَلَبُ العِلْمِ',
    storyText:
        'رَكِبَ أَرْنُوبٌ دَرَّاجَتَهُ فِي الحَدِيقَةِ بَعْدَ أَنْ قَالَ: «بِسْمِ اللهِ». رَأَى دِيكًا يَصِيحُ صَبَاحًا، '
        'وَدُبًّا قُطْنِيًّا فِي يَدِ أُخْتِهِ، فَدَعَا اللهَ: «رَبِّ زِدْنِي عِلْمًا!»',
    interactiveQuestion: 'هَلْ يَتَّصِلُ حَرْفُ الدَّالِ بِالحَرْفِ الَّذِي بَعْدَهُ؟ (لَا!)',
    parentTip: 'أَوْضِحُوا أَنَّ الدَّالَ مِنَ الحُرُوفِ الرَّافِسَةِ الَّتِي تَمُدُّ يَدًا وَاحِدَةً قَبْلَهَا فَقَطْ.',
    isFree: false,
    forms: [
      LetterExample(label: 'مُنْفَصِل', display: 'د', word: 'دُبٌّ', emoji: '🐻'),
      LetterExample(label: 'أَوَّلُ الكَلِمَة', display: 'دَ', word: 'دَرَّاجَةٌ', emoji: '🚲'),
      LetterExample(label: 'وَسَطُ الكَلِمَة', display: 'ـد', word: 'حَدِيقَةٌ', emoji: '🏡'),
      LetterExample(label: 'آخِرُ الكَلِمَة', display: 'ـد', word: 'يَدٌ', emoji: '✋'),
    ],
    harakat: [
      LetterExample(label: 'فَتْحَة', display: 'دَ', word: 'دَرَّاجَةٌ', emoji: '🚲'),
      LetterExample(label: 'ضَمَّة', display: 'دُ', word: 'دُبٌّ', emoji: '🐻'),
      LetterExample(label: 'كَسْرَة', display: 'دِ', word: 'دِيكٌ', emoji: '🐓'),
      LetterExample(label: 'سُكُون', display: 'دْ', word: 'مَدْرَسَةٌ', emoji: '🏫'),
    ],
    madds: [
      LetterExample(label: 'مَدُّ الأَلِف', display: 'دَا', word: 'دَارٌ', emoji: '🏡'),
      LetterExample(label: 'مَدُّ الوَاو', display: 'دُو', word: 'دُودَةٌ', emoji: '🐛'),
      LetterExample(label: 'مَدُّ اليَاء', display: 'دِي', word: 'دِيكٌ', emoji: '🐓'),
    ],
    quizOptions: [
      QuizOption(word: 'دُبٌّ', emoji: '🐻', isCorrect: true),
      QuizOption(word: 'قِطَّةٌ', emoji: '🐱', isCorrect: false),
      QuizOption(word: 'دِيكٌ', emoji: '🐓', isCorrect: true),
      QuizOption(word: 'مَاءٌ', emoji: '💧', isCorrect: false),
      QuizOption(word: 'دَرَّاجَةٌ', emoji: '🚲', isCorrect: true),
      QuizOption(word: 'سَاعَةٌ', emoji: '⏰', isCorrect: false),
    ],
  ),
  LetterStation(
    number: 9,
    letter: 'ذ',
    name: 'حَرْفُ الذَّالِ',
    title: 'ذُرَةُ الذَّكَاءِ وَالذِّكْرُ',
    valueTitle: 'أَذْكَارُ الصَّبَاحِ وَشُكْرُ اللهِ',
    storyText:
        'تَعَلَّمَ أَرْنُوبٌ أَذْكَارَ الصَّبَاحِ فَقَالَ: «أَصْبَحْنَا وَأَصْبَحَ المُلْكُ لِلَّهِ». '
        'بَعْدَ ذَلِكَ، شَاهَدَ ذِئْبًا صَغِيرًا فِي قِصَّتِهِ، وَأَكَلَ ذُرَةً صَفْرَاءَ لَذِيذَةً!',
    interactiveQuestion: 'كَيْفَ نَنْطِقُ حَرْفَ الذَّالِ؟ (بِطَرَفِ اللِّسَانِ مِثْلَ الثَّاءِ!)',
    parentTip: 'انْتَبِهُوا لِلنُّطْقِ السَّلِيمِ لِلذَّالِ حَتَّى لَا تَنْقَلِبَ زَايًا فِي القِرَاءَةِ.',
    isFree: false,
    forms: [
      LetterExample(label: 'مُنْفَصِل', display: 'ذ', word: 'ذُرَةٌ', emoji: '🌽'),
      LetterExample(label: 'أَوَّلُ الكَلِمَة', display: 'ذِ', word: 'ذِئْبٌ', emoji: '🐺'),
      LetterExample(label: 'وَسَطُ الكَلِمَة', display: 'ـذ', word: 'بَذْرَةٌ', emoji: '🌱'),
      LetterExample(label: 'آخِرُ الكَلِمَة', display: 'ـذ', word: 'قُنْفُذٌ', emoji: '🦔'),
    ],
    harakat: [
      LetterExample(label: 'فَتْحَة', display: 'ذَ', word: 'ذَهَبٌ', emoji: '🥇'),
      LetterExample(label: 'ضَمَّة', display: 'ذُ', word: 'ذُرَةٌ', emoji: '🌽'),
      LetterExample(label: 'كَسْرَة', display: 'ذِ', word: 'ذِئْبٌ', emoji: '🐺'),
      LetterExample(label: 'سُكُون', display: 'ذْ', word: 'مِذْيَاعٌ', emoji: '📻'),
    ],
    madds: [
      LetterExample(label: 'مَدُّ الأَلِف', display: 'ذَا', word: 'حِذَاءٌ', emoji: '👟'),
      LetterExample(label: 'مَدُّ الوَاو', display: 'ذُو', word: 'جُذُورٌ', emoji: '🌱'),
      LetterExample(label: 'مَدُّ اليَاء', display: 'ذِي', word: 'لَذِيذٌ', emoji: '😋'),
    ],
    quizOptions: [
      QuizOption(word: 'ذُرَةٌ', emoji: '🌽', isCorrect: true),
      QuizOption(word: 'ضِفْدَعٌ', emoji: '🐸', isCorrect: false),
      QuizOption(word: 'ذِئْبٌ', emoji: '🐺', isCorrect: true),
      QuizOption(word: 'كَعْكَةٌ', emoji: '🧁', isCorrect: false),
      QuizOption(word: 'ذُبَابَةٌ', emoji: '🪰', isCorrect: true),
      QuizOption(word: 'قَلْبٌ', emoji: '❤️', isCorrect: false),
    ],
  ),
  LetterStation(
    number: 10,
    letter: 'ر',
    name: 'حَرْفُ الرَّاءِ',
    title: 'رِيشَةُ الرَّحْمَةِ وَالرَّسْمُ',
    valueTitle: 'الرَّحْمَةُ وَالتَّبَسُّمُ',
    storyText:
        'وَجَدَ أَرْنُوبٌ رِيشَةً مُلَوَّنَةً فِي الحَدِيقَةِ بَعْدَ المَطَرِ، فَرَسَمَ طَائِرًا جَمِيلًا وَكَتَبَ رِسَالَةً لَطِيفَةً لِأُخْتِهِ. '
        'ثُمَّ رَتَّبَ الكُتُبَ عَلَى الرُّفُوفِ. قَالَ وَالِدُهُ: «الرَّحْمَةُ وَالنِّظَامُ يُسْعِدَانِ القُلُوبَ يَا أَرْنُوبُ!»',
    interactiveQuestion: 'أَيُّ حَيَوَانٍ نَرَى فِي المَدِّ بِالوَاوِ (رُو)؟ (خَرُوفٌ!)',
    parentTip: 'تَذَكَّرُوا أَنَّ الرَّاءَ لَا تَتَّصِلُ بِمَا بَعْدَهَا وَتَتَزَحْلَقُ تَحْتَ السَّطْرِ قَلِيلًا.',
    isFree: false,
    forms: [
      LetterExample(label: 'مُنْفَصِل', display: 'ر', word: 'فَأْرٌ', emoji: '🐭'),
      LetterExample(label: 'أَوَّلُ الكَلِمَة', display: 'رِ', word: 'رِيشَةٌ', emoji: '🪶'),
      LetterExample(label: 'وَسَطُ الكَلِمَة', display: 'ـر', word: 'بُرْتُقَالٌ', emoji: '🍊'),
      LetterExample(label: 'آخِرُ الكَلِمَة', display: 'ـر', word: 'قَمَرٌ', emoji: '🌙'),
    ],
    harakat: [
      LetterExample(label: 'فَتْحَة', display: 'رَ', word: 'رَجُلٌ', emoji: '👨'),
      LetterExample(label: 'ضَمَّة', display: 'رُ', word: 'رُفُوفٌ', emoji: '📚'),
      LetterExample(label: 'كَسْرَة', display: 'رِ', word: 'رِسَالَةٌ', emoji: '✉️'),
      LetterExample(label: 'سُكُون', display: 'رْ', word: 'بُرْتُقَالٌ', emoji: '🍊'),
    ],
    madds: [
      LetterExample(label: 'مَدُّ الأَلِف', display: 'رَا', word: 'فَرَاشَةٌ', emoji: '🦋'),
      LetterExample(label: 'مَدُّ الوَاو', display: 'رُو', word: 'خَرُوفٌ', emoji: '🐑'),
      LetterExample(label: 'مَدُّ اليَاء', display: 'رِي', word: 'رِيشَةٌ', emoji: '🪶'),
    ],
    quizOptions: [
      QuizOption(word: 'رِيشَةٌ', emoji: '🪶', isCorrect: true),
      QuizOption(word: 'شَاطِئٌ', emoji: '🏖️', isCorrect: false),
      QuizOption(word: 'رِسَالَةٌ', emoji: '✉️', isCorrect: true),
      QuizOption(word: 'كِتَابٌ', emoji: '📖', isCorrect: false),
      QuizOption(word: 'رُفُوفٌ', emoji: '📚', isCorrect: true),
      QuizOption(word: 'بَابٌ', emoji: '🚪', isCorrect: false),
    ],
  ),
];

const List<ExtraCardItem> kColorsAndFruits = [
  ExtraCardItem(word: 'أَصْفَرُ', emoji: '🟡', category: 'الألوان', colorValue: 0xFFF4C542),
  ExtraCardItem(word: 'أَحْمَرُ', emoji: '🔴', category: 'الألوان', colorValue: 0xFFE35D5B),
  ExtraCardItem(word: 'أَخْضَرُ', emoji: '🟢', category: 'الألوان', colorValue: 0xFF3DA979),
  ExtraCardItem(word: 'أَزْرَقُ', emoji: '🔵', category: 'الألوان', colorValue: 0xFF4A90D9),
  ExtraCardItem(word: 'بُرْتُقَالِيٌّ', emoji: '🟠', category: 'الألوان', colorValue: 0xFFF28C38),
  ExtraCardItem(word: 'بَنَفْسَجِيٌّ', emoji: '🟣', category: 'الألوان', colorValue: 0xFF8B62B8),
  ExtraCardItem(word: 'كِيوِي', emoji: '🥝', category: 'الفواكه', colorValue: 0xFF6AB04C),
  ExtraCardItem(word: 'تُفَّاحٌ', emoji: '🍎', category: 'الفواكه', colorValue: 0xFFE35D5B),
  ExtraCardItem(word: 'مَوْزٌ', emoji: '🍌', category: 'الفواكه', colorValue: 0xFFF4C542),
  ExtraCardItem(word: 'بُرْتُقَالٌ', emoji: '🍊', category: 'الفواكه', colorValue: 0xFFF28C38),
  ExtraCardItem(word: 'أَنَانَاسٌ', emoji: '🍍', category: 'الفواكه', colorValue: 0xFFE6B800),
  ExtraCardItem(word: 'فَرَاوِلَةٌ', emoji: '🍓', category: 'الفواكه', colorValue: 0xFFE55078),
];

const List<SafePlaylistItem> kSafeRecitationPlaylists = [
  SafePlaylistItem(
    title: 'جُزْءُ عَمَّ — تِلَاوَةٌ هَادِئَةٌ',
    subtitle: 'قَائِمَةٌ مُرَتَّبَةٌ لِلْمُرَاجَعَةِ وَالتَّرْدِيدِ مَعَ الطِّفْلِ',
    ageRange: '3 - 8 سَنَوَاتٍ',
    emoji: '📖',
    playlistUrl: 'https://www.youtube.com/@arabicandQuran1',
  ),
  SafePlaylistItem(
    title: 'قِصَصُ وَتَفْسِيرٌ مُبَسَّطٌ لِلصِّغَارِ',
    subtitle: 'مُحْتَوًى آمِنٌ بِدُونِ بَحْثٍ عَشْوَائِيٍّ',
    ageRange: '5 - 8 سَنَوَاتٍ',
    emoji: '🌙',
    playlistUrl: 'https://www.youtube.com/@arabicandQuran1',
  ),
  SafePlaylistItem(
    title: 'أَذْكَارُ الصَّبَاحِ وَالمَسَاءِ لِلْأَطْفَالِ',
    subtitle: 'لِلِاسْتِمَاعِ الهَادِئِ فِي الصَّبَاحِ وَقَبْلَ النَّوْمِ',
    ageRange: '3 - 8 سَنَوَاتٍ',
    emoji: '🤲',
    playlistUrl: 'https://www.youtube.com/@arabicandQuran1',
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentNavIndex = 0;
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  Future<bool> _showParentalGate() async {
    final rng = Random();
    final a = rng.nextInt(5) + 3;
    final b = rng.nextInt(4) + 2;

    final bool? passed = await showDialog<bool>(
      context: context,
      builder: (_) => _ParentalGateDialog(a: a, b: b),
    );

    if (passed != true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الإِجَابَةُ غَيْرُ صَحِيحَةٍ — لِلْأَبَوَيْنِ فَقَطْ.'),
        ),
      );
    }
    return passed == true;
  }

  void _openStation(LetterStation station) {
    final progress = ProgressService.instance;
    if (!progress.isStationUnlocked(station)) {
      if (!station.isFree && !progress.isSubscribed) {
        _openPaywallPrompt();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'أَتْمِمْ مَحَطَّةَ (${station.number - 1}) أَوَّلًا لِفَتْحِ ${station.name}! ⭐',
            ),
            backgroundColor: const Color(0xFFD97706),
          ),
        );
      }
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StationDetailScreen(
          station: station,
          onProgressChanged: _refresh,
        ),
      ),
    );
  }

  Future<void> _openPaywallPrompt() async {
    final allowed = await _showParentalGate();
    if (!allowed || !mounted) return;
    setState(() => _currentNavIndex = 3);
  }

  Future<void> _copyPlaylistSafely(SafePlaylistItem item) async {
    final allowed = await _showParentalGate();
    if (!allowed || !mounted) return;
    await Clipboard.setData(ClipboardData(text: item.playlistUrl));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تَمَّ نَسْخُ رَابِطِ "${item.title}" بِأَمَانٍ لِلْأَبَوَيْنِ.'),
        backgroundColor: const Color(0xFF2E9E76),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildPathPage(),
      _buildSafeRecitationPage(),
      _buildColorsFruitsPage(),
      _buildParentsPage(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF3),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E9E76),
        foregroundColor: Colors.white,
        title: const Text(
          'أرنوب الفصيح',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(255, 255, 255, 0.2),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  '⭐ ${ProgressService.instance.totalStars}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: pages[_currentNavIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentNavIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2E9E76),
        unselectedItemColor: const Color(0xFF7B8783),
        onTap: (idx) async {
          if (idx == 3) {
            final allowed = await _showParentalGate();
            if (!allowed || !mounted) return;
          }
          setState(() => _currentNavIndex = idx);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'المَسَارُ'),
          BottomNavigationBarItem(icon: Icon(Icons.shield_rounded), label: 'التِّلَاوَةُ'),
          BottomNavigationBarItem(icon: Icon(Icons.palette_rounded), label: 'الأَلْوَانُ'),
          BottomNavigationBarItem(icon: Icon(Icons.lock_person_rounded), label: 'الأَبَوَانِ'),
        ],
      ),
    );
  }

  Widget _buildPathPage() {
    final progress = ProgressService.instance;
    final doneCount = progress.completedStations.length;
    final double ratio = doneCount / kLetterStations.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2E9E76), Color(0xFF47B891)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'مَسَارُ التَّأْسِيسِ اليَوْمِيِّ (15 دَقِيقَةً)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'بِيئَةٌ عَرَبِيَّةٌ بِدُونِ إِعْلَانَاتٍ • أَتَمَّ طِفْلُكَ $doneCount مِنْ 10 مَحَطَّاتٍ',
                style: const TextStyle(color: Color(0xFFE5FAF2), fontSize: 14),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 10,
                  backgroundColor: const Color.fromRGBO(255, 255, 255, 0.3),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF5B742)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...kLetterStations.map((station) {
          final done = progress.completedStations.contains(station.number);
          final unlocked = progress.isStationUnlocked(station);
          final paidLocked = !station.isFree && !progress.isSubscribed;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => _openStation(station),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: done
                      ? const Color(0xFFE7F7F0)
                      : unlocked
                          ? Colors.white
                          : const Color(0xFFF3EFE6),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: done
                        ? const Color(0xFF2E9E76)
                        : unlocked
                            ? const Color(0xFFF5B742)
                            : const Color(0xFFD8D0C2),
                    width: unlocked || done ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: done
                            ? const Color(0xFF2E9E76)
                            : unlocked
                                ? const Color(0xFFFFF3D6)
                                : const Color(0xFFE4DDD1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        station.letter,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: done
                              ? Colors.white
                              : unlocked
                                  ? const Color(0xFF8C5B00)
                                  : const Color(0xFF8A8378),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            children: [
                              Text(
                                'مَحَطَّةٌ ${station.number}: ${station.name}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFF1E3A34),
                                ),
                              ),
                              if (station.isFree)
                                _tag('مَجَّانِيٌّ', const Color(0xFFDDF5E9), const Color(0xFF1F7A5A))
                              else if (paidLocked)
                                _tag('اشْتِرَاكٌ', const Color(0xFFFFF3D6), const Color(0xFF8C5B00)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            station.title,
                            style: const TextStyle(fontSize: 14, color: Color(0xFF53615D)),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      done
                          ? Icons.check_circle_rounded
                          : unlocked
                              ? Icons.play_circle_fill_rounded
                              : Icons.lock_rounded,
                      size: 32,
                      color: done
                          ? const Color(0xFF2E9E76)
                          : unlocked
                              ? const Color(0xFFF5B742)
                              : const Color(0xFFA0988A),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSafeRecitationPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE7F7F0),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Text(
            'رُكْنُ التِّلَاوَةِ الآمِنُ (مَجَّانِيٌّ)\nقَوَائِمُ تِلَاوَةٍ وَتَفْسِيرٍ مُنَظَّمَةٌ — نَسْخُ الرَّابِطِ لَا يَتِمُّ إِلَّا مِنْ خِلَالِ بَوَّابَةِ الأَبَوَيْنِ.',
            style: TextStyle(fontSize: 15, height: 1.6, color: Color(0xFF1E3A34)),
          ),
        ),
        const SizedBox(height: 14),
        ...kSafeRecitationPlaylists.map((item) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE3DBCC)),
            ),
            child: Row(
              children: [
                Text(item.emoji, style: const TextStyle(fontSize: 38)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A34),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.subtitle}\nالعُمْرُ: ${item.ageRange}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF5D6B67),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _copyPlaylistSafely(item),
                  icon: const Icon(Icons.copy_rounded, color: Color(0xFF2E9E76)),
                  tooltip: 'نَسْخُ الرَّابِطِ (لِلْأَبَوَيْنِ)',
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildColorsFruitsPage() {
    final colors = kColorsAndFruits.where((e) => e.category == 'الألوان').toList();
    final fruits = kColorsAndFruits.where((e) => e.category == 'الفواكه').toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'الأَلْوَانُ التَّفَاعُلِيَّةُ',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF1E3A34)),
        ),
        const SizedBox(height: 10),
        _buildExtraGrid(colors),
        const SizedBox(height: 20),
        const Text(
          'الفَوَاكِهُ اللَّذِيذَةُ',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF1E3A34)),
        ),
        const SizedBox(height: 10),
        _buildExtraGrid(fruits),
      ],
    );
  }

  Widget _buildExtraGrid(List<ExtraCardItem> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.95,
      ),
      itemCount: items.length,
      itemBuilder: (ctx, i) {
        final item = items[i];
        return InkWell(
          onTap: () {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text('${item.emoji}  ${item.word}'),
                backgroundColor: Color(item.colorValue),
                duration: const Duration(milliseconds: 1100),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Color(item.colorValue), width: 2.2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item.emoji, style: const TextStyle(fontSize: 34)),
                const SizedBox(height: 6),
                Text(
                  item.word,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A34),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildParentsPage() {
    final progress = ProgressService.instance;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF9CDAC0), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'لَوْحَةُ تَقَدُّمِ طِفْلِكَ 📊',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text('• المَحَطَّاتُ المُكْتَمِلَةُ: ${progress.completedStations.length} مِنْ 10'),
              Text('• الأَلْعَابُ المُتْقَنَةُ: ${progress.quizDoneStations.length} مِنْ 10'),
              Text('• مَجْمُوعُ النُّجُومِ: ${progress.totalStars} ⭐'),
              Text(
                '• الحَالَةُ: ${progress.isSubscribed ? "مُشْتَرِكٌ كَامِلٌ ✅" : "نُسْخَةٌ مَجَّانِيَّةٌ (أ - ب)"}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFF5B742)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'فَتْحُ كَامِلِ المَسَارِ (بِكُودِ التَّفْعِيلِ)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'رُبْعُ سَاعَةٍ آمِنَةٍ يَوْمِيًّا تُؤَسِّسُ ابْنَكَ فِي العَرَبِيَّةِ وَالقُرْآنِ بِدُونِ إِعْلَانَاتٍ.\n(كُودُ التَّجْرِبَةِ الحَالِيِّ: ARNOOB2026)',
                style: TextStyle(fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _codeController,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: 'أَدْخِلْ كُودَ التَّفْعِيلِ',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E9E76),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () async {
                    final ok = await progress.activateWithCode(_codeController.text);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? 'تَمَّ تَفْعِيلُ كَامِلِ المَحَطَّاتِ الـ 10 بِنَجَاحٍ! 🎉'
                              : 'كُودُ التَّفْعِيلِ غَيْرُ صَحِيحٍ.',
                        ),
                        backgroundColor:
                            ok ? const Color(0xFF2E9E76) : const Color(0xFFD9534F),
                      ),
                    );
                    if (ok) _refresh();
                  },
                  child: const Text('تَفْعِيلُ كَامِلِ المَسَارِ'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE3DBCC)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مُؤَقِّتُ الجَلْسَةِ اليَوْمِيِّ المُقْتَرَحُ: ${progress.dailyLimitMinutes} دَقِيقَةً',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Slider(
                min: 10,
                max: 30,
                divisions: 4,
                value: progress.dailyLimitMinutes.toDouble(),
                activeColor: const Color(0xFF2E9E76),
                onChanged: (val) async {
                  await progress.setDailyLimit(val.round());
                  _refresh();
                },
              ),
              TextButton.icon(
                onPressed: () async {
                  await progress.resetProgress();
                  _refresh();
                },
                icon: const Icon(Icons.refresh_rounded, color: Color(0xFFD9534F)),
                label: const Text(
                  'إِعَادَةُ تَعْيِينِ تَقَدُّمِ الطِّفْلِ',
                  style: TextStyle(color: Color(0xFFD9534F)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tag(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }
}

class _ParentalGateDialog extends StatefulWidget {
  final int a;
  final int b;

  const _ParentalGateDialog({required this.a, required this.b});

  @override
  State<_ParentalGateDialog> createState() => _ParentalGateDialogState();
}

class _ParentalGateDialogState extends State<_ParentalGateDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final expected = widget.a + widget.b;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text('بَوَّابَةُ الأَبَوَيْنِ 🔒', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'لِحِمَايَةِ الطِّفْلِ، أَجِبْ عَنِ السُّؤَالِ التَّالِي:',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'كَمْ يُسَاوِي:  ${widget.a} + ${widget.b}  ؟',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: 'الإِجَابَةُ',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('إِلْغَاءٌ'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E9E76),
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            final ans = int.tryParse(_controller.text.trim());
            Navigator.of(context).pop(ans == expected);
          },
          child: const Text('دُخُولٌ'),
        ),
      ],
    );
  }
}

class StationDetailScreen extends StatefulWidget {
  final LetterStation station;
  final VoidCallback onProgressChanged;

  const StationDetailScreen({
    super.key,
    required this.station,
    required this.onProgressChanged,
  });

  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen> {
  final Set<int> _selectedCorrectIndexes = {};
  final Set<int> _wrongFlashIndexes = {};
  bool _answerRevealed = false;
  final List<Offset?> _points = [];
  Color _brushColor = const Color(0xFF2E9E76);

  int get _totalCorrectOptions =>
      widget.station.quizOptions.where((opt) => opt.isCorrect).length;

  Future<void> _handleQuizTap(int index, QuizOption option) async {
    if (option.isCorrect) {
      if (_selectedCorrectIndexes.contains(index)) return;
      setState(() {
        _selectedCorrectIndexes.add(index);
        _wrongFlashIndexes.remove(index);
      });
      if (_selectedCorrectIndexes.length == _totalCorrectOptions) {
        await ProgressService.instance.markQuizDone(widget.station.number);
        widget.onProgressChanged();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('أَحْسَنْتَ يَا بَطَلُ! نَجْمَتَانِ لِإِتْقَانِ اللُّعْبَةِ! ⭐'),
            backgroundColor: Color(0xFF2E9E76),
          ),
        );
      }
    } else {
      setState(() => _wrongFlashIndexes.add(index));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'حَاوِلْ مَرَّةً أُخْرَى! نَبْحَثُ عَنْ كَلِمَةٍ تَبْدَأُ بِحَرْفِ (${widget.station.letter})',
          ),
          backgroundColor: const Color(0xFFD97706),
          duration: const Duration(milliseconds: 1300),
        ),
      );
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (mounted) {
          setState(() => _wrongFlashIndexes.remove(index));
        }
      });
    }
  }

  Future<void> _completeStation() async {
    await ProgressService.instance.markTraceDone(widget.station.number);
    await ProgressService.instance.markStationCompleted(widget.station.number);
    widget.onProgressChanged();
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('وِسَامُ ${widget.station.name}! 🏅', textAlign: TextAlign.center),
        content: const Text(
          'مَا شَاءَ اللهُ! أَتَمَّ طِفْلُكَ مَحَطَّةَ اليَوْمِ بِنَجَاحٍ وَحَصَلَ عَلَى نُجُومِ الإِتْقَانِ!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, height: 1.5),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E9E76),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('العَوْدَةُ لِخَرِيطَةِ المَحَطَّاتِ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFBF3),
        appBar: AppBar(
          backgroundColor: const Color(0xFF2E9E76),
          foregroundColor: Colors.white,
          title: Text('المَحَطَّةُ ${s.number}: ${s.name}'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Color(0xFFD5F5E7),
            indicatorColor: Color(0xFFF5B742),
            indicatorWeight: 4,
            tabs: [
              Tab(icon: Icon(Icons.menu_book_rounded), text: '1. اِسْمَعْ وَشَاهِدْ'),
              Tab(icon: Icon(Icons.sports_esports_rounded), text: '2. اِلْعَبْ وَثَبِّتْ'),
              Tab(icon: Icon(Icons.draw_rounded), text: '3. اُرْسُمْ وَتَدَرَّبْ'),
            ],
          ),
        ),
        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          children: [_buildStoryTab(s), _buildQuizTab(s), _buildTraceTab(s)],
        ),
      ),
    );
  }

  Widget _buildStoryTab(LetterStation s) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFE7F7F0),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF9CDAC0), width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 82,
                height: 82,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  s.letter,
                  style: const TextStyle(
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F7A5A),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A34),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3D6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'القِيمَةُ: ${s.valueTitle}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF8C5B00),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (s.videoPlaceholderNote != null)
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EFE6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.ondemand_video_rounded, color: Color(0xFF2E9E76)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'مَسَاحَةٌ جَاهِزَةٌ لِإِدْرَاجِ فِيدِيُو القِصَّةِ وَالصَّوْتِ: ${s.videoPlaceholderNote}',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF4F5D59)),
                  ),
                ),
              ],
            ),
          ),
        _sectionCard(
          title: 'قِصَّةُ المَحَطَّةِ',
          icon: Icons.auto_stories_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.storyText,
                style: const TextStyle(fontSize: 19, height: 1.85, color: Color(0xFF1E3A34)),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: () => setState(() => _answerRevealed = !_answerRevealed),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF5B742)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'سُؤَالٌ تَفَاعُلِيٌّ لِلطِّفْلِ (انْتَظِرُوا ثَانِيَتَيْنِ):',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF8C5B00),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.interactiveQuestion,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E3A34),
                        ),
                      ),
                      if (_answerRevealed) ...[
                        const SizedBox(height: 6),
                        Text(
                          'مُمْتَازٌ! لِنَنْتَقِلَ إِلَى لُعْبَةِ حَرْفِ (${s.letter})! ⭐',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E9E76),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _sectionCard(
          title: 'أَشْكَالُ حَرْفِ (${s.letter})',
          icon: Icons.view_week_rounded,
          child: _buildExamplesGrid(s.forms),
        ),
        const SizedBox(height: 14),
        _sectionCard(
          title: 'الحَرَكَاتُ القَصِيرَةُ وَالسُّكُونُ',
          icon: Icons.music_note_rounded,
          child: _buildExamplesGrid(s.harakat),
        ),
        const SizedBox(height: 14),
        _sectionCard(
          title: 'المُدُودُ الخَاصَّةُ بِحَرْفِ (${s.letter})',
          icon: Icons.record_voice_over_rounded,
          child: _buildExamplesGrid(s.madds),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildQuizTab(LetterStation s) {
    final bool allFound =
        _selectedCorrectIndexes.length == _totalCorrectOptions ||
            ProgressService.instance.quizDoneStations.contains(s.number);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: allFound ? const Color(0xFFE7F7F0) : const Color(0xFFFFF3D6),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Text(
                  allFound
                      ? 'رَائِعٌ! وَجَدْتَ كُلَّ كَلِمَاتِ حَرْفِ (${s.letter})! ⭐'
                      : 'اضْغَطْ عَلَى كُلِّ صُورَةٍ تَبْدَأُ بِحَرْفِ (${s.letter})',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A34),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'الكَلِمَاتُ الصَّحِيحَةُ: ${_selectedCorrectIndexes.length} / $_totalCorrectOptions',
                  style: const TextStyle(fontSize: 15, color: Color(0xFF4F5D59)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.08,
            ),
            itemCount: s.quizOptions.length,
            itemBuilder: (context, index) {
              final opt = s.quizOptions[index];
              final isSelected = _selectedCorrectIndexes.contains(index);
              final isWrong = _wrongFlashIndexes.contains(index);

              Color bg = Colors.white;
              Color border = const Color(0xFFDDD5C7);
              if (isSelected) {
                bg = const Color(0xFFDDF5E9);
                border = const Color(0xFF2E9E76);
              } else if (isWrong) {
                bg = const Color(0xFFFFECEA);
                border = const Color(0xFFD9534F);
              }

              return InkWell(
                onTap: () => _handleQuizTap(index, opt),
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: border, width: 2.2),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(opt.emoji, style: const TextStyle(fontSize: 48)),
                      const SizedBox(height: 8),
                      Text(
                        opt.word,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A34),
                        ),
                      ),
                      if (isSelected)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            'صَحِيحٌ ⭐',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F7A5A),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTraceTab(LetterStation s) {
    final bool isAlreadyDone =
        ProgressService.instance.completedStations.contains(s.number);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EFE6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'تَوْجِيهُ وَلِيِّ الأَمْرِ: ${s.parentTip}',
              style: const TextStyle(fontSize: 14, color: Color(0xFF3E4E4A)),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _colorDot(const Color(0xFF2E9E76)),
              _colorDot(const Color(0xFFE35D5B)),
              _colorDot(const Color(0xFF4A90D9)),
              _colorDot(const Color(0xFFF28C38)),
              const Spacer(),
              TextButton.icon(
                onPressed: () => setState(() => _points.clear()),
                icon: const Icon(Icons.cleaning_services_rounded),
                label: const Text('مَسْحُ اللَّوْحَةِ'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF9CDAC0), width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: Text(
                        s.letter,
                        style: const TextStyle(
                          fontSize: 210,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE8ECE9),
                        ),
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (details) => setState(() => _points.add(details.localPosition)),
                      onPanUpdate: (details) => setState(() => _points.add(details.localPosition)),
                      onPanEnd: (_) => setState(() => _points.add(null)),
                      child: CustomPaint(
                        painter: _TracePainter(points: _points, color: _brushColor),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E9E76),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: _completeStation,
            icon: Icon(isAlreadyDone ? Icons.check_circle_rounded : Icons.emoji_events_rounded),
            label: Text(
              isAlreadyDone
                  ? 'أَتْمَمْتَ هَذِهِ المَحَطَّةَ — إِعَادَةُ الحِفْظِ'
                  : 'إِتْمَامُ مَحَطَّةِ (${s.letter}) وَفَتْحُ التَّالِيَةِ 🏅',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _colorDot(Color color) {
    final bool active = _brushColor == color;
    return GestureDetector(
      onTap: () => setState(() => _brushColor = color),
      child: Container(
        margin: const EdgeInsets.only(left: 8),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: active ? const Color(0xFF1E3A34) : Colors.transparent,
            width: 3,
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7DFD1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF2E9E76)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A34),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildExamplesGrid(List<LetterExample> items) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: items.map((item) {
        return Container(
          width: 146,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF3),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2DACB)),
          ),
          child: Column(
            children: [
              Text(item.label, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7773))),
              const SizedBox(height: 4),
              Text(
                item.display,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F7A5A),
                ),
              ),
              Text(item.emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 4),
              Text(
                item.word,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E3A34),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _TracePainter extends CustomPainter {
  final List<Offset?> points;
  final Color color;

  _TracePainter({required this.points, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      if (p1 != null && p2 != null) {
        canvas.drawLine(p1, p2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TracePainter oldDelegate) => true;
}
