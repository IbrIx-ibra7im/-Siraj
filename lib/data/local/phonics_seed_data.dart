import 'package:my_app/data/models/phonics_models.dart';

class PhonicsSeedData {
  static List<PhonicsLevel> levels() => const [
        PhonicsLevel(
          levelNumber: 1,
          titleAr: 'المستوى ١: الحروف الأبجدية',
          titleEn: 'Level 1: Alphabet',
          subtitleAr: 'تعلم شكل واسم الحروف الـ ٢٦ مع أمثلة وصور',
          subtitleEn: 'Learn all 26 uppercase & lowercase letters with examples',
          xpReward: 30,
          kind: 'alphabet',
        ),
        PhonicsLevel(
          levelNumber: 2,
          titleAr: 'المستوى ٢: أصوات الحروف',
          titleEn: 'Level 2: Letter Sounds',
          subtitleAr: 'التمييز بين اسم الحرف وصوته الحقيقي داخل الكلمة',
          subtitleEn: 'Distinguish letter names from real phonics letter sounds',
          xpReward: 35,
          kind: 'sounds',
        ),
        PhonicsLevel(
          levelNumber: 3,
          titleAr: 'المستوى ٣: الحروف المتحركة',
          titleEn: 'Level 3: Vowels',
          subtitleAr: 'أصوات A, E, I, O, U القصيرة والطويلة مع التدريب',
          subtitleEn: 'Short and long sounds for A, E, I, O, U',
          xpReward: 40,
          kind: 'vowels',
        ),
        PhonicsLevel(
          levelNumber: 4,
          titleAr: 'المستوى ٤: الحروف الساكنة',
          titleEn: 'Level 4: Consonants',
          subtitleAr: 'أصوات الحروف الساكنة وربطها بالحروف المتحركة',
          subtitleEn: 'Consonant sounds and linking them with vowels',
          xpReward: 40,
          kind: 'consonants',
        ),
        PhonicsLevel(
          levelNumber: 5,
          titleAr: 'المستوى ٥: دمج الحروف',
          titleEn: 'Level 5: Phonics Blending',
          subtitleAr: 'لوحة دمج الحروف الساكنة مع المتحركة (BA, BE, BI...)',
          subtitleEn: 'Interactive consonant + vowel syllable blending board',
          xpReward: 50,
          kind: 'blending',
        ),
        PhonicsLevel(
          levelNumber: 6,
          titleAr: 'المستوى ٦: الكلمات القصيرة',
          titleEn: 'Level 6: Short Words',
          subtitleAr: 'تكوين كلمات حقيقية مثل CAT, BAT, PEN, SIT, DOG, SUN',
          subtitleEn: 'Build CVC words like CAT, BAT, PEN, SIT, DOG, SUN',
          xpReward: 50,
          kind: 'short_words',
        ),
        PhonicsLevel(
          levelNumber: 7,
          titleAr: 'المستوى ٧: الحروف المتحركة الطويلة',
          titleEn: 'Level 7: Long Vowels',
          subtitleAr: 'أنماط المد الطويل مثل CAKE, BIKE, HOME, CUBE, TREE',
          subtitleEn: 'Long vowel patterns like CAKE, BIKE, HOME, CUBE, TREE',
          xpReward: 55,
          kind: 'long_vowels',
        ),
        PhonicsLevel(
          levelNumber: 8,
          titleAr: 'المستوى ٨: الحروف المركبة والصامتة',
          titleEn: 'Level 8: Digraphs & Silent Letters',
          subtitleAr: 'أصوات SH, CH, TH, PH والحروف التي لا تُنطق (know, write)',
          subtitleEn: 'Digraphs and silent letters (know, write, lamb, night)',
          xpReward: 60,
          kind: 'digraphs_silent',
        ),
        PhonicsLevel(
          levelNumber: 9,
          titleAr: 'المستوى ٩: قراءة الكلمات',
          titleEn: 'Level 9: Word Reading',
          subtitleAr: 'قراءة كلمات متعددة المقاطع والتمييز الصوتي والكتابي',
          subtitleEn: 'Read complete words with audio feedback and quizzes',
          xpReward: 60,
          kind: 'word_reading',
        ),
        PhonicsLevel(
          levelNumber: 10,
          titleAr: 'المستوى ١٠: قراءة الجمل',
          titleEn: 'Level 10: Sentence Reading',
          subtitleAr: 'قراءة جمل كاملة بالفهم والنطق الصحيح والضغط على الكلمات',
          subtitleEn: 'Read full sentences with pronunciation and Arabic meaning',
          xpReward: 80,
          kind: 'sentence_reading',
        ),
      ];

  static List<PhonicsVowelItem> vowels() => const [
        PhonicsVowelItem(
          letter: 'A',
          shortSound: '/æ/',
          shortSpeakText: 'ah',
          shortApproxAr: 'أَ (فتحة خفيفة ممدودة قليلاً)',
          shortExamples: ['cat', 'bat', 'apple', 'hat'],
          longSound: '/eɪ/',
          longSpeakText: 'ay',
          longApproxAr: 'آي / إي (مثل اسم الحرف A)',
          longExamples: ['cake', 'make', 'rain', 'name'],
        ),
        PhonicsVowelItem(
          letter: 'E',
          shortSound: '/e/',
          shortSpeakText: 'eh',
          shortApproxAr: 'إِ / إَه (كسرة خفيفة)',
          shortExamples: ['pen', 'bed', 'egg', 'ten'],
          longSound: '/iː/',
          longSpeakText: 'ee',
          longApproxAr: 'إي (مد طويل)',
          longExamples: ['tree', 'see', 'knee', 'he'],
        ),
        PhonicsVowelItem(
          letter: 'I',
          shortSound: '/ɪ/',
          shortSpeakText: 'ih',
          shortApproxAr: 'إِ (كسرة سريعة قصيرة)',
          shortExamples: ['sit', 'fish', 'ship', 'milk'],
          longSound: '/aɪ/',
          longSpeakText: 'eye',
          longApproxAr: 'آي (مثل اسم الحرف I)',
          longExamples: ['bike', 'like', 'night', 'kite'],
        ),
        PhonicsVowelItem(
          letter: 'O',
          shortSound: '/ɒ/',
          shortSpeakText: 'aw',
          shortApproxAr: 'أو (ضمة مفتوحة قصيرة)',
          shortExamples: ['dog', 'box', 'clock', 'hot'],
          longSound: '/oʊ/',
          longSpeakText: 'oh',
          longApproxAr: 'أو (مد طويل مثل اسم الحرف O)',
          longExamples: ['home', 'go', 'know', 'boat'],
        ),
        PhonicsVowelItem(
          letter: 'U',
          shortSound: '/ʌ/',
          shortSpeakText: 'uh',
          shortApproxAr: 'أَ / أُه (صوت خفيف من الحلق)',
          shortExamples: ['sun', 'cup', 'bus', 'run'],
          longSound: '/juː/',
          longSpeakText: 'you',
          longApproxAr: 'يو (مد طويل)',
          longExamples: ['cube', 'use', 'tube', 'music'],
        ),
      ];

  static List<PhonicsConsonantItem> consonants() => const [
        PhonicsConsonantItem(letter: 'B', soundSymbol: '/b/', speakText: 'buh', approxAr: 'بْ', guideAr: 'أطبق الشفتين برفق مع اهتزاز خفيف.', sampleWord: 'bat', sampleMeaningAr: 'مضرب / خفاش'),
        PhonicsConsonantItem(letter: 'C', soundSymbol: '/k/', speakText: 'kuh', approxAr: 'كْ (أو سْ قبل e, i, y)', guideAr: 'غالباً يُنطق كافاً مثل cat.', sampleWord: 'cat', sampleMeaningAr: 'قطة'),
        PhonicsConsonantItem(letter: 'D', soundSymbol: '/d/', speakText: 'duh', approxAr: 'دْ', guideAr: 'طرف اللسان خلف الأسنان العليا.', sampleWord: 'dog', sampleMeaningAr: 'كلب'),
        PhonicsConsonantItem(letter: 'F', soundSymbol: '/f/', speakText: 'fff', approxAr: 'فْ', guideAr: 'الأسنان العليا على الشفة السفلى مع هواء.', sampleWord: 'fish', sampleMeaningAr: 'سمكة'),
        PhonicsConsonantItem(letter: 'G', soundSymbol: '/ɡ/', speakText: 'guh', approxAr: 'غْ / جْ مصرية', guideAr: 'صوت قاسٍ من مؤخرة اللسان.', sampleWord: 'go', sampleMeaningAr: 'يذهب'),
        PhonicsConsonantItem(letter: 'H', soundSymbol: '/h/', speakText: 'huh', approxAr: 'هـْ', guideAr: 'زفير هواء خفيف من الحلق.', sampleWord: 'hat', sampleMeaningAr: 'قبعة'),
        PhonicsConsonantItem(letter: 'J', soundSymbol: '/dʒ/', speakText: 'juh', approxAr: 'جْ معطشة', guideAr: 'مثل الجيم المعطشة في العربية.', sampleWord: 'jam', sampleMeaningAr: 'مربى'),
        PhonicsConsonantItem(letter: 'K', soundSymbol: '/k/', speakText: 'kuh', approxAr: 'كْ', guideAr: 'نفخة خفيفة من مؤخرة اللسان.', sampleWord: 'kite', sampleMeaningAr: 'طائرة ورقية'),
        PhonicsConsonantItem(letter: 'L', soundSymbol: '/l/', speakText: 'lll', approxAr: 'لْ', guideAr: 'طرف اللسان على اللثة العليا.', sampleWord: 'lion', sampleMeaningAr: 'أسد'),
        PhonicsConsonantItem(letter: 'M', soundSymbol: '/m/', speakText: 'mmm', approxAr: 'مْ', guideAr: 'أطبق الشفتين مع رنين بالأنف.', sampleWord: 'map', sampleMeaningAr: 'خريطة'),
        PhonicsConsonantItem(letter: 'N', soundSymbol: '/n/', speakText: 'nnn', approxAr: 'نْ', guideAr: 'طرف اللسان أعلى الفم مع غنة خفيفة.', sampleWord: 'nest', sampleMeaningAr: 'عش'),
        PhonicsConsonantItem(letter: 'P', soundSymbol: '/p/', speakText: 'puh', approxAr: 'پْ (باء بدفع هواء)', guideAr: 'ادفع هواءً قوياً عند فتح الشفتين.', sampleWord: 'pen', sampleMeaningAr: 'قلم'),
        PhonicsConsonantItem(letter: 'Q', soundSymbol: '/kw/', speakText: 'kwuh', approxAr: 'كْو', guideAr: 'يتبعه U غالباً ويُنطق كْو.', sampleWord: 'queen', sampleMeaningAr: 'ملكة'),
        PhonicsConsonantItem(letter: 'R', soundSymbol: '/r/', speakText: 'rrr', approxAr: 'رْ ناعمة', guideAr: 'ارفع طرف اللسان دون لمس سقف الفم.', sampleWord: 'run', sampleMeaningAr: 'يجري'),
        PhonicsConsonantItem(letter: 'S', soundSymbol: '/s/', speakText: 'sss', approxAr: 'سْ', guideAr: 'صفير خفيف بالسين.', sampleWord: 'sun', sampleMeaningAr: 'شمس'),
        PhonicsConsonantItem(letter: 'T', soundSymbol: '/t/', speakText: 'tuh', approxAr: 'تْ', guideAr: 'تاء خفيفة مع دفع هواء بسيط.', sampleWord: 'ten', sampleMeaningAr: 'عشرة'),
        PhonicsConsonantItem(letter: 'V', soundSymbol: '/v/', speakText: 'vvv', approxAr: 'ڤْ (فاء باهتزاز)', guideAr: 'مثل F مع اهتزاز الأحبال الصوتية.', sampleWord: 'van', sampleMeaningAr: 'شاحنة صغيرة'),
        PhonicsConsonantItem(letter: 'W', soundSymbol: '/w/', speakText: 'wuh', approxAr: 'وْ', guideAr: 'ضم الشفتين كالواو ثم افتحهما.', sampleWord: 'water', sampleMeaningAr: 'ماء'),
        PhonicsConsonantItem(letter: 'X', soundSymbol: '/ks/', speakText: 'ks', approxAr: 'كْس', guideAr: 'يجمع صوت الكاف والسين.', sampleWord: 'box', sampleMeaningAr: 'صندوق'),
        PhonicsConsonantItem(letter: 'Y', soundSymbol: '/j/', speakText: 'yuh', approxAr: 'يْ', guideAr: 'ياء خفيفة في أول الكلمة.', sampleWord: 'yellow', sampleMeaningAr: 'أصفر'),
        PhonicsConsonantItem(letter: 'Z', soundSymbol: '/z/', speakText: 'zzz', approxAr: 'زْ', guideAr: 'زاي قوية مع اهتزاز.', sampleWord: 'zebra', sampleMeaningAr: 'حمار وحشي'),
      ];

  static const List<String> blendingConsonants = [
    'B',
    'F',
    'M',
    'S',
    'T',
    'C',
    'D',
    'H',
    'L',
    'N',
    'P',
    'R',
  ];

  static const List<String> blendingVowels = ['A', 'E', 'I', 'O', 'U'];

  static List<PhonicsSyllable> syllables() {
    final data = <PhonicsSyllable>[
      // B
      const PhonicsSyllable(consonant: 'B', vowel: 'A', syllable: 'BA', speakText: 'bah', approxAr: 'با (قصيرة: بَ)', isRealWord: false, exampleWords: ['bat', 'bag', 'bad']),
      const PhonicsSyllable(consonant: 'B', vowel: 'E', syllable: 'BE', speakText: 'beh', approxAr: 'بي/بِه (أو كلمة be)', isRealWord: true, exampleWords: ['bed', 'bell', 'best']),
      const PhonicsSyllable(consonant: 'B', vowel: 'I', syllable: 'BI', speakText: 'bih', approxAr: 'بِـ', isRealWord: false, exampleWords: ['big', 'bin', 'bit']),
      const PhonicsSyllable(consonant: 'B', vowel: 'O', syllable: 'BO', speakText: 'baw', approxAr: 'بو', isRealWord: false, exampleWords: ['box', 'boy', 'boss']),
      const PhonicsSyllable(consonant: 'B', vowel: 'U', syllable: 'BU', speakText: 'buh', approxAr: 'بَـ (مضمومة خفيفة)', isRealWord: false, exampleWords: ['bus', 'bug', 'but']),

      // F
      const PhonicsSyllable(consonant: 'F', vowel: 'A', syllable: 'FA', speakText: 'fah', approxAr: 'فا (فَـ)', isRealWord: false, exampleWords: ['fan', 'fat', 'fast']),
      const PhonicsSyllable(consonant: 'F', vowel: 'E', syllable: 'FE', speakText: 'feh', approxAr: 'فِه', isRealWord: false, exampleWords: ['fed', 'fell', 'felt']),
      const PhonicsSyllable(consonant: 'F', vowel: 'I', syllable: 'FI', speakText: 'fih', approxAr: 'فِـ', isRealWord: false, exampleWords: ['fish', 'fit', 'fix']),
      const PhonicsSyllable(consonant: 'F', vowel: 'O', syllable: 'FO', speakText: 'faw', approxAr: 'فو', isRealWord: false, exampleWords: ['fox', 'fog', 'for']),
      const PhonicsSyllable(consonant: 'F', vowel: 'U', syllable: 'FU', speakText: 'fuh', approxAr: 'فَـ/فُـ', isRealWord: false, exampleWords: ['fun', 'full', 'fur']),

      // M
      const PhonicsSyllable(consonant: 'M', vowel: 'A', syllable: 'MA', speakText: 'mah', approxAr: 'ما (مَـ)', isRealWord: false, exampleWords: ['map', 'mat', 'man']),
      const PhonicsSyllable(consonant: 'M', vowel: 'E', syllable: 'ME', speakText: 'meh', approxAr: 'مِه (أو كلمة me)', isRealWord: true, exampleWords: ['men', 'met', 'mess']),
      const PhonicsSyllable(consonant: 'M', vowel: 'I', syllable: 'MI', speakText: 'mih', approxAr: 'مِـ', isRealWord: false, exampleWords: ['milk', 'mix', 'miss']),
      const PhonicsSyllable(consonant: 'M', vowel: 'O', syllable: 'MO', speakText: 'maw', approxAr: 'مو', isRealWord: false, exampleWords: ['mom', 'mop', 'more']),
      const PhonicsSyllable(consonant: 'M', vowel: 'U', syllable: 'MU', speakText: 'muh', approxAr: 'مَـ/مُـ', isRealWord: false, exampleWords: ['mud', 'mug', 'must']),

      // S
      const PhonicsSyllable(consonant: 'S', vowel: 'A', syllable: 'SA', speakText: 'sah', approxAr: 'سا (سَـ)', isRealWord: false, exampleWords: ['sat', 'sad', 'sand']),
      const PhonicsSyllable(consonant: 'S', vowel: 'E', syllable: 'SE', speakText: 'seh', approxAr: 'سِه', isRealWord: false, exampleWords: ['set', 'sell', 'send']),
      const PhonicsSyllable(consonant: 'S', vowel: 'I', syllable: 'SI', speakText: 'sih', approxAr: 'سِـ', isRealWord: false, exampleWords: ['sit', 'six', 'sing']),
      const PhonicsSyllable(consonant: 'S', vowel: 'O', syllable: 'SO', speakText: 'saw', approxAr: 'سو (كلمة so)', isRealWord: true, exampleWords: ['so', 'sock', 'soft']),
      const PhonicsSyllable(consonant: 'S', vowel: 'U', syllable: 'SU', speakText: 'suh', approxAr: 'سَـ/سُـ', isRealWord: false, exampleWords: ['sun', 'sum', 'such']),

      // T
      const PhonicsSyllable(consonant: 'T', vowel: 'A', syllable: 'TA', speakText: 'tah', approxAr: 'تا (تَـ)', isRealWord: false, exampleWords: ['tap', 'tan', 'tag']),
      const PhonicsSyllable(consonant: 'T', vowel: 'E', syllable: 'TE', speakText: 'teh', approxAr: 'تِه', isRealWord: false, exampleWords: ['ten', 'tell', 'test']),
      const PhonicsSyllable(consonant: 'T', vowel: 'I', syllable: 'TI', speakText: 'tih', approxAr: 'تِـ', isRealWord: false, exampleWords: ['tin', 'tip', 'till']),
      const PhonicsSyllable(consonant: 'T', vowel: 'O', syllable: 'TO', speakText: 'taw', approxAr: 'تو (كلمة to)', isRealWord: true, exampleWords: ['top', 'toy', 'to']),
      const PhonicsSyllable(consonant: 'T', vowel: 'U', syllable: 'TU', speakText: 'tuh', approxAr: 'تَـ/تُـ', isRealWord: false, exampleWords: ['tub', 'tug', 'turn']),
    ];

    // Generate remaining consonant-vowel combinations systematically so the full 12x5 board is complete
    final extraMap = <String, List<String>>{
      'C': ['cat', 'cell', 'city', 'cow', 'cup'],
      'D': ['dad', 'desk', 'dig', 'dog', 'duck'],
      'H': ['hat', 'hen', 'hit', 'hot', 'hug'],
      'L': ['lamp', 'leg', 'lip', 'log', 'luck'],
      'N': ['nap', 'net', 'nib', 'not', 'nut'],
      'P': ['pan', 'pen', 'pig', 'pot', 'pup'],
      'R': ['rat', 'red', 'rip', 'rock', 'run'],
    };

    const vowelPhonetic = {
      'A': ('ah', 'ا/أَ'),
      'E': ('eh', 'ِه'),
      'I': ('ih', 'ِـ'),
      'O': ('aw', 'و'),
      'U': ('uh', 'ُ/أَ'),
    };

    const consAr = {
      'C': 'ك',
      'D': 'د',
      'H': 'هـ',
      'L': 'ل',
      'N': 'ن',
      'P': 'ب/پ',
      'R': 'ر',
    };

    for (final entry in extraMap.entries) {
      final c = entry.key;
      for (var i = 0; i < blendingVowels.length; i++) {
        final v = blendingVowels[i];
        final vp = vowelPhonetic[v]!;
        final syl = '$c$v';
        data.add(
          PhonicsSyllable(
            consonant: c,
            vowel: v,
            syllable: syl,
            speakText: '${c.toLowerCase()}${vp.$1}',
            approxAr: '${consAr[c]}${vp.$2}',
            isRealWord: false,
            exampleWords: [entry.value[i]],
          ),
        );
      }
    }

    return data;
  }

  static List<WordBuildingItem> wordBuildingItems() => const [
        // Level 6: Short CVC Words
        WordBuildingItem(
          id: 'wb-cat',
          word: 'CAT',
          parts: ['C', 'A', 'T'],
          partSounds: ['kuh', 'ah', 'tuh'],
          phonetic: '/kæt/',
          meaningAr: 'قطة',
          emoji: '🐱',
          levelNumber: 6,
        ),
        WordBuildingItem(
          id: 'wb-bat',
          word: 'BAT',
          parts: ['B', 'A', 'T'],
          partSounds: ['buh', 'ah', 'tuh'],
          phonetic: '/bæt/',
          meaningAr: 'خفاش / مضرب',
          emoji: '🦇',
          levelNumber: 6,
        ),
        WordBuildingItem(
          id: 'wb-pen',
          word: 'PEN',
          parts: ['P', 'E', 'N'],
          partSounds: ['puh', 'eh', 'nnn'],
          phonetic: '/pen/',
          meaningAr: 'قلم حبر',
          emoji: '🖊️',
          levelNumber: 6,
        ),
        WordBuildingItem(
          id: 'wb-sit',
          word: 'SIT',
          parts: ['S', 'I', 'T'],
          partSounds: ['sss', 'ih', 'tuh'],
          phonetic: '/sɪt/',
          meaningAr: 'يجلس',
          emoji: '🪑',
          levelNumber: 6,
        ),
        WordBuildingItem(
          id: 'wb-dog',
          word: 'DOG',
          parts: ['D', 'O', 'G'],
          partSounds: ['duh', 'aw', 'guh'],
          phonetic: '/dɒɡ/',
          meaningAr: 'كلب',
          emoji: '🐶',
          levelNumber: 6,
        ),
        WordBuildingItem(
          id: 'wb-sun',
          word: 'SUN',
          parts: ['S', 'U', 'N'],
          partSounds: ['sss', 'uh', 'nnn'],
          phonetic: '/sʌn/',
          meaningAr: 'شمس',
          emoji: '☀️',
          levelNumber: 6,
        ),
        WordBuildingItem(
          id: 'wb-map',
          word: 'MAP',
          parts: ['M', 'A', 'P'],
          partSounds: ['mmm', 'ah', 'puh'],
          phonetic: '/mæp/',
          meaningAr: 'خريطة',
          emoji: '🗺️',
          levelNumber: 6,
        ),
        WordBuildingItem(
          id: 'wb-bed',
          word: 'BED',
          parts: ['B', 'E', 'D'],
          partSounds: ['buh', 'eh', 'duh'],
          phonetic: '/bed/',
          meaningAr: 'سرير',
          emoji: '🛏️',
          levelNumber: 6,
        ),

        // Level 7: Long Vowel Words
        WordBuildingItem(
          id: 'wb-cake',
          word: 'CAKE',
          parts: ['C', 'A', 'K', 'E'],
          partSounds: ['kuh', 'ay', 'kuh', ''],
          phonetic: '/keɪk/',
          meaningAr: 'كعكة',
          emoji: '🎂',
          levelNumber: 7,
        ),
        WordBuildingItem(
          id: 'wb-bike',
          word: 'BIKE',
          parts: ['B', 'I', 'K', 'E'],
          partSounds: ['buh', 'eye', 'kuh', ''],
          phonetic: '/baɪk/',
          meaningAr: 'دراجة',
          emoji: '🚲',
          levelNumber: 7,
        ),
        WordBuildingItem(
          id: 'wb-home',
          word: 'HOME',
          parts: ['H', 'O', 'M', 'E'],
          partSounds: ['huh', 'oh', 'mmm', ''],
          phonetic: '/hoʊm/',
          meaningAr: 'منزل',
          emoji: '🏠',
          levelNumber: 7,
        ),
        WordBuildingItem(
          id: 'wb-tree',
          word: 'TREE',
          parts: ['T', 'R', 'EE'],
          partSounds: ['tuh', 'rrr', 'ee'],
          phonetic: '/triː/',
          meaningAr: 'شجرة',
          emoji: '🌳',
          levelNumber: 7,
        ),

        // Level 9: Word Reading
        WordBuildingItem(
          id: 'wb-fish',
          word: 'FISH',
          parts: ['F', 'I', 'SH'],
          partSounds: ['fff', 'ih', 'shh'],
          phonetic: '/fɪʃ/',
          meaningAr: 'سمكة',
          emoji: '🐟',
          levelNumber: 9,
        ),
        WordBuildingItem(
          id: 'wb-ship',
          word: 'SHIP',
          parts: ['SH', 'I', 'P'],
          partSounds: ['shh', 'ih', 'puh'],
          phonetic: '/ʃɪp/',
          meaningAr: 'سفينة',
          emoji: '🚢',
          levelNumber: 9,
        ),
      ];

  static List<PhonicsSentenceItem> sentences() => const [
        PhonicsSentenceItem(
          id: 'sent-1',
          sentenceEn: 'A fat cat sat on a mat.',
          sentenceAr: 'جلست قطة سمينة على سجادة.',
          focusPattern: 'Short A (-at)',
        ),
        PhonicsSentenceItem(
          id: 'sent-2',
          sentenceEn: 'Ben has a red pen on his bed.',
          sentenceAr: 'لدى بن قلم أحمر على سريره.',
          focusPattern: 'Short E (-en / -ed)',
        ),
        PhonicsSentenceItem(
          id: 'sent-3',
          sentenceEn: 'The big dog can sit in the sun.',
          sentenceAr: 'يستطيع الكلب الكبير الجلوس في الشمس.',
          focusPattern: 'Short I / O / U',
        ),
        PhonicsSentenceItem(
          id: 'sent-4',
          sentenceEn: 'We ride a bike home at night.',
          sentenceAr: 'نركب الدراجة إلى المنزل ليلاً.',
          focusPattern: 'Long Vowels & Silent GH',
        ),
      ];
}
