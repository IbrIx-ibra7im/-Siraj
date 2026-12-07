// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'سراج';

  @override
  String get brandTitle => 'سراج | Siraj';

  @override
  String get welcomeToUniMate => 'مرحباً بك في سراج';

  @override
  String get welcomeBilingual => 'أهلاً بك · Welcome';

  @override
  String deviceLanguageDetected(String language) {
    return 'تم اكتشاف لغة جهازك: $language';
  }

  @override
  String get arabicLabel => 'العربية';

  @override
  String get arabicSubtitle => 'واجهة من اليمين إلى اليسار (RTL)';

  @override
  String get englishLabel => 'English';

  @override
  String get englishSubtitle => 'Left-to-right interface (LTR)';

  @override
  String get continueBtn => 'متابعة · Continue';

  @override
  String get changeLanguageLaterHint => 'يمكنك تغيير اللغة لاحقاً من الإعدادات';

  @override
  String get rtlLabel => 'RTL';

  @override
  String get ltrLabel => 'LTR';

  @override
  String get currentLanguage => 'اللغة الحالية';

  @override
  String get savedLocally => 'محفوظ محلياً';

  @override
  String get syncedToAccount => 'متزامن مع الحساب';

  @override
  String get pendingSync => 'بانتظار المزامنة';

  @override
  String get offlineMode => 'وضع بدون إنترنت';

  @override
  String get onlineMode => 'متصل';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String get syncCompleted => 'تمت المزامنة مع الحساب بنجاح';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get close => 'إغلاق';

  @override
  String get ok => 'حسناً';

  @override
  String get done => 'تم';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navLessons => 'الدروس';

  @override
  String get navSpeak => 'نُطق';

  @override
  String get navDictionary => 'القاموس';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get learnerTitle => 'طالب العلم';

  @override
  String totalXpLabel(String xp) {
    return '$xp XP';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes دقيقة';
  }

  @override
  String xpRewardBadge(String xp) {
    return '+$xp XP';
  }

  @override
  String get categoriesTitle => 'أقسام التعلم';

  @override
  String get catWords => 'الكلمات';

  @override
  String get catGrammar => 'القواعد';

  @override
  String get catPhrases => 'العبارات';

  @override
  String get catMyDictionary => 'قاموسي';

  @override
  String get catAlphabetCompound => 'الحروف والمركبة';

  @override
  String get catPrepositions => 'حروف الجر';

  @override
  String get catQuizzes => 'اختبارات';

  @override
  String get catVideoClips => 'التعلم من مقاطع الفيديو';

  @override
  String lessonsCountLabel(String count) {
    return '$count دروس';
  }

  @override
  String videosCountLabel(String count) {
    return '$count مقطعاً';
  }

  @override
  String get videoClipsTitle => 'التعلم من مقاطع الفيديو';

  @override
  String get videoPlaylistSubtitle => 'سلسلة التلقين السمعي · مقاطع ملكة الثلج';

  @override
  String get searchVideosHint => 'ابحث عن مقطع برقم الحلقة أو العنوان...';

  @override
  String get filterUnwatched => 'غير مكتمل';

  @override
  String get filterWatched => 'تمت المشاهدة';

  @override
  String get watchVideoBtn => 'تشغيل المقطع على يوتيوب';

  @override
  String get markAsWatchedBtn => 'تحديد كمُشاهد (+٣٠ XP)';

  @override
  String get watchedBadge => 'مُكتمل';

  @override
  String videoWatchedProgress(String watched, String total) {
    return 'تمت مشاهدة $watched من $total مقطعاً';
  }

  @override
  String get refreshPlaylistBtn => 'تحديث المقاطع';

  @override
  String get playlistRefreshed => 'تم تحديث قائمة المقاطع في Hive';

  @override
  String get videoShadowingTipsTitle => 'طريقة المذاكرة بالتلقين السمعي';

  @override
  String get videoShadowingTip1 =>
      '١. استمع للجملة الإنجليزية بتركيز أولاً دون ترجمة.';

  @override
  String get videoShadowingTip2 =>
      '٢. كرّر النطق بصوتٍ عالٍ مباشرة وبنفس الإيقاع.';

  @override
  String get videoShadowingTip3 =>
      '٣. راجع الكلمات الأساسية بالأسفل مع النطق دون إنترنت.';

  @override
  String get videoNotesSectionTitle => 'كلمات هذا المقطع (مرجع المذاكرة)';

  @override
  String get videoWordEnHint => 'اكتب كلمة أو جملة من الفيديو...';

  @override
  String get videoMeaningArHint => 'المعنى بالعربية أو ملاحظة (اختياري)...';

  @override
  String get saveVideoWordBtn => 'حفظ في مرجع المذاكرة';

  @override
  String get videoStudyRefTitle => 'مرجع كلمات الفيديو';

  @override
  String get noSavedVideoWordsYet =>
      'لا توجد كلمات محفوظة لهذا المقطع بعد. أضف الكلمات أثناء المشاهدة للمراجعة!';

  @override
  String get wordSavedToast => 'تم حفظ الكلمة في مرجع المذاكرة';

  @override
  String savedWordsCountLabel(String count) {
    return '$count كلمة محفوظة';
  }

  @override
  String get phonicsHubTitle => 'مسار الصوتيات والقراءة (Phonics)';

  @override
  String get phonicsHubSubtitle =>
      '١٠ مستويات متدرجة من الحروف إلى قراءة الجمل الكاملة';

  @override
  String get catPhonicsSystem => 'الصوتيات والقراءة';

  @override
  String get phonicsLevelsCount => '١٠ مستويات';

  @override
  String levelLabel(int num) {
    return 'المستوى $num';
  }

  @override
  String get levelLockedMsg => 'أكمل المستوى السابق لفتح هذا المستوى';

  @override
  String get completeLevelBtn => 'إتمام المستوى';

  @override
  String get levelCompletedBadge => 'مكتمل';

  @override
  String get slowAudioLabel => 'تشغيل بطيء للمبتدئين';

  @override
  String get normalAudioLabel => 'سرعة عادية';

  @override
  String get repeatListenBtn => 'تكرار';

  @override
  String get letterNameLabel => 'اسم الحرف';

  @override
  String get letterSoundLabel => 'صوت الحرف';

  @override
  String get howToPronounceLabel => 'طريقة النطق';

  @override
  String get arabicApproxLabel => 'التقريب بالعربية';

  @override
  String get exampleWordLabel => 'مثال كلمة';

  @override
  String get vowelsLessonTitle => 'الحروف المتحركة (A · E · I · O · U)';

  @override
  String get shortVowelLabel => 'حركة قصيرة (Short)';

  @override
  String get longVowelLabel => 'حركة طويلة (Long)';

  @override
  String get consonantsLessonTitle => 'الحروف الساكنة وأصواتها';

  @override
  String get blendingTitle => 'لوحة دمج الحروف (Phonics Blending)';

  @override
  String get blendingSubtitle =>
      'اختر حرفاً ساكناً وحرفاً متحركاً لتكوين وسماع المقطع الصوتي';

  @override
  String get consonantColorLabel => 'حرف ساكن';

  @override
  String get vowelColorLabel => 'حرف متحرك';

  @override
  String get blendingNote =>
      'ملاحظة تعليمية: يتم تشغيل الصوت الإنجليزي الفعلي للمقطع وليس اسم الحرف، وبعض المقاطع هي أنماط صوتية داخل الكلمات وليست كلمات مستقلة.';

  @override
  String get wordsWithPatternLabel => 'كلمات تستخدم هذا النمط';

  @override
  String get wordBuildingTitle => 'تكوين الكلمات (Word Building)';

  @override
  String get wordBuildingSubtitle =>
      'ادمج أصوات الحروف تدريجياً لتكوين كلمات حقيقية';

  @override
  String get playStepByStepBtn => 'دمج الأصوات تدريجياً';

  @override
  String get buildYourWordLabel => 'اضغط على الحروف بالترتيب لتكوين الكلمة:';

  @override
  String get resetWordBtn => 'إعادة';

  @override
  String get wordReadingTitle => 'تدريب قراءة الكلمات';

  @override
  String get sentenceReadingTitle => 'تدريب قراءة الجمل';

  @override
  String get phonicsQuizTitle => 'تمارين الصوتيات التفاعلية';

  @override
  String get typeWhatYouHearHint => 'اكتب الكلمة التي سمعتها...';

  @override
  String get checkAnswerBtn => 'تحقق من الإجابة';

  @override
  String get fillMissingLetterPrompt => 'اختر الحرف الناقص لإكمال الكلمة:';

  @override
  String get matchPicturePrompt => 'طابق الصورة مع الكلمة الصحيحة:';

  @override
  String get listenChooseLetterPrompt => 'استمع إلى الصوت واختر الحرف:';

  @override
  String get chooseSoundForLetterPrompt => 'اختر الصوت الصحيح للحرف:';

  @override
  String get assembleSyllablePrompt => 'ركّب المقطع الصوتي الذي سمعته:';

  @override
  String get distinguishSoundsPrompt => 'استمع وميّز بين الأصوات المتشابهة:';

  @override
  String get syncPhonicsContentBtn => 'تحديث محتوى الصوتيات';

  @override
  String get phonicsContentUpdated => 'تم تحديث محتوى الصوتيات وحفظه في Hive';

  @override
  String get speakStudioTitle => 'استوديو النطق';

  @override
  String get speakStudioSubtitle =>
      'استمع وقارن النطق الأمريكي والبريطاني دون إنترنت';

  @override
  String get typeWordToSpeakTitle => 'اكتب أي كلمة أو جملة لنطقها';

  @override
  String get typeWordToSpeakHint =>
      'اكتب كلمة أو جملة إنجليزية (مثل: beautiful أو How are you?)';

  @override
  String get pronounceBtn => 'انطق الكلمة';

  @override
  String get recentSpokenWords => 'كلمات نُطقت مؤخراً';

  @override
  String get enterWordPrompt => 'اكتب كلمة أولاً للاستماع لنطقها';

  @override
  String get videoPlayingInApp => 'تشغيل الفيديو داخل التطبيق';

  @override
  String get openInYoutubeBtn => 'فتح في يوتيوب';

  @override
  String get videoOfflineNotice =>
      'اتصل بالإنترنت لتشغيل المقطع داخل التطبيق. مراجعة الكلمات تعمل دون إنترنت.';

  @override
  String get speakCompareSoundsTitle => 'تدريب الفروق الصوتية';

  @override
  String get speakChallengeTitle => 'تحدي الاستماع السريع';

  @override
  String get speakChallengePrompt => 'استمع إلى الكلمة ثم اختر الكلمة الصحيحة:';

  @override
  String get speakNewChallengeBtn => 'كلمة جديدة';

  @override
  String get lesson5Title => 'الدرس الخامس: الحروف المركبة';

  @override
  String get lesson5Subtitle =>
      'تعلم نطق وكتابة SH, CH, TH, PH, WH, CK, NG وغيرها';

  @override
  String get lesson6Title => 'الدرس السادس: النفي في الإنجليزية';

  @override
  String get lesson6Subtitle =>
      'كيف تنفي الجمل باستخدام not, don\'t, doesn\'t, didn\'t';

  @override
  String get affirmativeLabel => 'الجملة المثبتة';

  @override
  String get negativeLabel => 'الجملة المنفية';

  @override
  String get negationRuleLabel => 'قاعدة النفي';

  @override
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get signUpTitle => 'إنشاء حساب';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get displayNameLabel => 'اسم الطالب';

  @override
  String get signInBtn => 'دخول';

  @override
  String get signUpBtn => 'إنشاء حساب';

  @override
  String get switchToSignUp => 'مستخدم جديد في سراج؟ أنشئ حساباً';

  @override
  String get switchToSignIn => 'لديك حساب بالفعل؟ سجّل الدخول';

  @override
  String get continueAsGuest => 'دخول الضيف';

  @override
  String get signOutBtn => 'تسجيل الخروج';

  @override
  String get guestUser => 'طالب ضيف';

  @override
  String get invalidEmailError => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get passwordTooShortError =>
      'كلمة المرور يجب أن تكون ٦ أحرف على الأقل';

  @override
  String get authRequiredFieldError => 'هذا الحقل مطلوب';

  @override
  String get authNetworkError =>
      'لا يوجد اتصال بالإنترنت. يمكنك المتابعة بدون إنترنت أو كضيف.';

  @override
  String get authInvalidCredentialsError =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String signedInAs(String name) {
    return 'مسجل باسم $name';
  }

  @override
  String get accountSyncedNotice => 'تم تحميل تفضيلات الحساب ومزامنتها';

  @override
  String dashboardGreeting(String name) {
    return 'أهلاً، $name';
  }

  @override
  String get dashboardSubtitle => 'رفيقك لتعلم الإنجليزية';

  @override
  String get dailyGoalTitle => 'نسبة الإنجاز اليومية';

  @override
  String dailyProgressLabel(String percent) {
    return '$percent% من الهدف اليومي';
  }

  @override
  String get studyScheduleTitle => 'الجداول الدراسية';

  @override
  String get weeklyStatsTitle => 'الإحصاءات والمخططات الأسبوعية';

  @override
  String get quickAccessLessons => 'الدروس المميزة';

  @override
  String get offlineReadyTitle => 'قاعدة بيانات Hive المحلية';

  @override
  String audioFilesCachedCount(String count) {
    return '$count ملف صوتي محفوظ في Hive';
  }

  @override
  String get downloadAllAudio => 'حفظ كل الصوتيات للعمل دون إنترنت';

  @override
  String get downloadingAudio => 'جارٍ حفظ الملفات الصوتية في Hive...';

  @override
  String get audioPreloadComplete =>
      'تم حفظ جميع الملفات الصوتية في Hive للعمل دون إنترنت';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get refreshNotificationsBtn => 'تحديث الإشعارات';

  @override
  String get markAllReadBtn => 'تحديد الكل كمقروء';

  @override
  String get noNotificationsYet => 'لا توجد إشعارات حالياً';

  @override
  String get notificationsUpdated => 'تم تحديث الإشعارات';

  @override
  String get notificationsSyncSource => 'مُزامن من GitHub · محفوظ في Hive';

  @override
  String get openLinkBtn => 'فتح الرابط';

  @override
  String get sampleNotificationReminderTitle => 'تذكير المذاكرة اليومي';

  @override
  String get sampleNotificationReminderBody =>
      'تابع الدرس الثالث: الفواكه وتدرّب على النطق.';

  @override
  String get sampleNotificationStreakTitle => 'جاهز دون إنترنت';

  @override
  String get sampleNotificationStreakBody =>
      'دروسك وملفاتك الصوتية محفوظة محلياً في قاعدة بيانات Hive.';

  @override
  String get completedLessonsCount => 'الدروس';

  @override
  String get wordsLearnedCount => 'الكلمات';

  @override
  String get quizzesPassedCount => 'الاختبارات';

  @override
  String get scheduleAlphabet => 'الحروف الإنجليزية (Aa - Zz)';

  @override
  String get scheduleTemplates => 'الكلمات الأساسية والأفعال والأسئلة';

  @override
  String get scheduleFruits => 'الفواكه والترجمة بالضغط';

  @override
  String get scheduleSilentLetters => 'الحروف التي لا تُنطق وقواعدها';

  @override
  String get daySat => 'السبت';

  @override
  String get daySun => 'الأحد';

  @override
  String get dayMon => 'الإثنين';

  @override
  String get dayTue => 'الثلاثاء';

  @override
  String get dayWed => 'الأربعاء';

  @override
  String get dayThu => 'الخميس';

  @override
  String get dayFri => 'الجمعة';

  @override
  String get lessonsTitle => 'الدروس';

  @override
  String lessonProgress(int current, int total) {
    return 'الدرس $current من $total';
  }

  @override
  String get explanationTitle => 'الشرح';

  @override
  String get arabicLangOption => 'العربية';

  @override
  String get englishLangOption => 'English';

  @override
  String get usAccentBtn => 'أمريكي US';

  @override
  String get ukAccentBtn => 'بريطاني UK';

  @override
  String get showTranslation => 'إظهار الترجمة';

  @override
  String get hideTranslation => 'إخفاء الترجمة';

  @override
  String get showPronunciation => 'إظهار النطق';

  @override
  String get hidePronunciation => 'إخفاء النطق';

  @override
  String get startExercise => 'ابدأ التمرين';

  @override
  String get practiceMode => 'وضع التدريب';

  @override
  String get practiceModeDesc =>
      'إخفاء المعنى لاختبار نفسك واحتساب النتيجة في الإنجاز اليومي';

  @override
  String get tapWordHint => 'اضغط على أي كلمة لمعرفة معناها بالعربية.';

  @override
  String get wordMeaningTitle => 'معنى الكلمة';

  @override
  String get listenBtn => 'استماع';

  @override
  String get noTranslationFound => 'لا توجد ترجمة';

  @override
  String get readExplanationAloud => 'قراءة الشرح صوتياً';

  @override
  String get audioSavedInHive => 'تشغيل من ملف الصوت المحفوظ في Hive';

  @override
  String get audioSynthesizedOffline => 'تم توليد الصوت محلياً وحفظه في Hive';

  @override
  String get audioTtsFallback => 'تشغيل عبر محرك النطق في الجهاز';

  @override
  String get cacheAudioBtn => 'حفظ الصوت في Hive';

  @override
  String get lesson1Title => 'الدرس الأول: الحروف الإنجليزية';

  @override
  String get lesson1Subtitle => 'شكلان لكل حرف: كبير وصغير';

  @override
  String get tabTwoShapes => 'شكلان';

  @override
  String get tabLetters => 'الحروف';

  @override
  String get tabBP => 'B - P';

  @override
  String get tabCapital => 'كابيتال';

  @override
  String get tabReview => 'مراجعة';

  @override
  String get everyLetterTwoShapes => 'كل حرف إنجليزي له شكلان!';

  @override
  String get alphabetNoteZ => 'حرف Zz: زي (US) / زِد (UK)';

  @override
  String get bpComparisonTitle => 'المقارنة بين P و B';

  @override
  String get bpComparisonDesc =>
      'العربية لا تحتوي على صوت P، لذا يُدرَّب المتعلم على التفريق بينه وبين B.';

  @override
  String get bpAirTestHint =>
      'نصيحة: ضع ورقة أمام فمك — تتحرك مع P (مثل pen) وتبقى ثابتة مع B (مثل book).';

  @override
  String get capitalRulesTitle => 'متى يُستخدم الحرف الكبير (Capital)';

  @override
  String get capitalRuleStart => 'في بداية كل جملة (مثل: Today is sunny.)';

  @override
  String get capitalRuleProper =>
      'مع أسماء الأعلام والمدن والأيام (مثل: Ali, Cairo, Monday)';

  @override
  String get capitalRulePronounI => 'الضمير I (أنا) يُكتب كبيراً دائماً';

  @override
  String get matchUpperLower => 'مطابقة الحرف الكبير بالصغير';

  @override
  String get chooseArabicName => 'اختيار اسم الحرف بالعربية';

  @override
  String get listenAndChoose => 'الاستماع واختيار الشكل الصحيح';

  @override
  String get lesson2Title => 'الدرس الثاني: قوالب المحتوى';

  @override
  String get lesson2Subtitle => 'الكلمات الأساسية، الأفعال، والأسئلة الشائعة';

  @override
  String get templateBasicWordsTitle => 'الكلمات الأساسية';

  @override
  String get templateVerbsTitle => 'الأفعال: المضارع والماضي';

  @override
  String get templatePhrasesTitle => 'أسئلة شائعة';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterPronouns => 'ضمائر';

  @override
  String get filterVerbs => 'أفعال';

  @override
  String get filterPrepositions => 'حروف جر';

  @override
  String get presentColumn => 'Present · المضارع';

  @override
  String get pastColumn => 'Past · الماضي';

  @override
  String get revealMeaning => 'اضغط لإظهار المعنى';

  @override
  String get selfTestCompleted =>
      'تم تسجيل نقطة تدريب ذاتي (+٥٪ للإنجاز اليومي)';

  @override
  String get lesson3Title => 'الدرس الثالث: الفواكه';

  @override
  String get lesson3Subtitle => 'أسماء الفواكه الشائعة مع النطق والأمثلة';

  @override
  String get inlineQuizTitle => 'اختبار';

  @override
  String get inlineQuizQuestion => 'ما معنى كلمة \"apple\" بالعربية؟';

  @override
  String get lesson4Title => 'الدرس الرابع: الحروف التي لا تُنطق';

  @override
  String get lesson4Subtitle => 'حروف تُكتب في الكلمة ولا يُلفظ صوتها';

  @override
  String get ruleLabel => 'القاعدة';

  @override
  String get conditionLabel => 'الشرط';

  @override
  String get reasonLabel => 'السبب';

  @override
  String get exceptionsLabel => 'الاستثناءات';

  @override
  String get examplesLabel => 'أمثلة';

  @override
  String get whySilentTitle => 'لماذا توجد الحروف الصامتة؟';

  @override
  String get rulesTableTitle => 'القواعد والشروط والاستثناءات';

  @override
  String get learnerNotesTitle => 'ملاحظات للمتعلم';

  @override
  String get learnerNote1 =>
      'الاستثناءات كثيرة، فيُتعلَّم نطق الكلمة مع شكلها ولا يُكتفى بالقاعدة.';

  @override
  String get learnerNote2 =>
      'في النطق البريطاني لا يُنطق حرف R بعد حرف العلة في معظم اللهجات (مثل car و teacher)، بخلاف الأمريكي.';

  @override
  String get learnerNote3 =>
      'الحرف الصامت يُحدَّد في البيانات برقم موضعه داخل الكلمة، فلا يُعتمد على التخمين.';

  @override
  String get silentExerciseChooseLetter => 'اختيار الحرف الصامت في كلمة';

  @override
  String get silentExerciseClassifyRule =>
      'تصنيف الكلمات بحسب القاعدة (kn و wr و mb)';

  @override
  String get silentExerciseListenTap =>
      'الاستماع والضغط على الحرف الذي لم يُنطق';

  @override
  String get testYourselfTitle => 'اختبر نفسك';

  @override
  String get quizTitle => 'التمرين';

  @override
  String questionProgress(int current, int total) {
    return 'سؤال $current من $total';
  }

  @override
  String get correctAnswer => 'إجابة صحيحة!';

  @override
  String get wrongAnswer => 'إجابة غير صحيحة';

  @override
  String get explanationLabel => 'التوضيح';

  @override
  String get nextQuestion => 'السؤال التالي';

  @override
  String get finishQuiz => 'إنهاء التمرين';

  @override
  String get quizScoreTitle => 'انتهى التمرين';

  @override
  String quizScoreResult(int score, int total) {
    return 'النتيجة: $score من $total';
  }

  @override
  String get playAgain => 'أعد التدريب';

  @override
  String get dictionaryTitle => 'القاموس الإنجليزي-العربي';

  @override
  String get searchWordHint =>
      'اكتب كلمة إنجليزية (مثل apple أو knife أو go)...';

  @override
  String get lookupPipelineTitle => 'مسار البحث';

  @override
  String lookupStepNormalized(String word) {
    return 'الكلمة بعد التنظيف: $word';
  }

  @override
  String get lookupStepHive => 'تم العثور عليها محلياً في Hive';

  @override
  String get lookupStepSupabase => 'تم الجلب من Supabase والحفظ في Hive';

  @override
  String get lookupStepNotFound => 'غير موجودة في Hive أو Supabase';

  @override
  String get offlineDictionaryReady =>
      'يعمل دون إنترنت عبر قاعدة بيانات Hive المحلية';

  @override
  String get allVocabulary => 'المفردات المحفوظة';

  @override
  String get clearSearch => 'مسح';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguagePath => 'الإعدادات › اللغة';

  @override
  String get settingsAudioPath => 'الإعدادات › الصوت واللغة';

  @override
  String get appLanguage => 'لغة التطبيق';

  @override
  String get instantSwitchTitle => 'تطبيق فوري';

  @override
  String get instantSwitchDesc =>
      'تتغير اللغة والاتجاه فوراً دون إعادة تشغيل التطبيق، وتُحفظ محلياً في Hive.';

  @override
  String get explanationLanguage => 'لغة الشرح';

  @override
  String get audioLanguage => 'لغة الصوت التعليمي';

  @override
  String get englishAccent => 'لهجة النطق الإنجليزي';

  @override
  String get speakerVoiceTitle => 'صوت الناطق (بنت / ولد)';

  @override
  String get femaleSpeakerLabel => 'بنت';

  @override
  String get maleSpeakerLabel => 'ولد';

  @override
  String get voiceFemaleCalm => 'سارة · بنت هادئ';

  @override
  String get voiceFemaleClear => 'لينا · بنت واضح';

  @override
  String get voiceMaleDeep => 'عمر · ولد رزين';

  @override
  String get voiceMaleClear => 'آدم · ولد واضح';

  @override
  String get previewVoiceBtn => 'معاينة الصوت';

  @override
  String get voicePreviewSample => 'Hello, welcome to Siraj!';

  @override
  String get readArabicExplanationTitle => 'قراءة الشرح العربي صوتياً';

  @override
  String get readArabicExplanationDesc =>
      'عند الحاجة، من زر الاستماع في كل درس.';

  @override
  String get enabledLabel => 'مفعّل';

  @override
  String get disabledLabel => 'معطّل';

  @override
  String get hiveOfflineStorageTitle =>
      'قاعدة بيانات Hive المحلية وحفظ الصوتيات';

  @override
  String hiveCachedLessons(String count) {
    return 'الدروس المحفوظة: $count';
  }

  @override
  String hiveCachedVocab(String count) {
    return 'المفردات المحفوظة: $count';
  }

  @override
  String hiveCachedAudio(String count) {
    return 'الملفات الصوتية في Hive: $count';
  }

  @override
  String hiveStorageSize(String kb) {
    return 'حجم الصوتيات المحفوظة: $kb كيلوبايت';
  }

  @override
  String get simulateOfflineMode => 'تشغيل وضع انقطاع الإنترنت (اختبار محلي)';

  @override
  String get simulateOfflineDesc =>
      'إجبار التطبيق على العمل من بيانات وملفات صوت Hive فقط دون إنترنت.';

  @override
  String get clearAudioCache => 'مسح ذاكرة الصوت في Hive';

  @override
  String get audioCacheCleared => 'تم مسح الملفات الصوتية من Hive';

  @override
  String get accountSectionTitle => 'الحساب';

  @override
  String get settingsUpdatesTitle => 'تحديثات التطبيق';

  @override
  String currentVersionLabel(String version) {
    return 'الإصدار الحالي: $version';
  }

  @override
  String get autoCheckUpdatesTitle => 'فحص التحديثات تلقائياً عند التشغيل';

  @override
  String get autoCheckUpdatesDesc =>
      'فحص هادئ في الخلفية عبر GitHub Releases عند فتح التطبيق.';

  @override
  String get checkForUpdatesNow => 'البحث عن تحديثات الآن';

  @override
  String get checkingForUpdates => 'جارٍ البحث عن تحديثات...';

  @override
  String appIsUpToDate(String version) {
    return 'التطبيق محدّث بالفعل بأحدث إصدار ($version)';
  }

  @override
  String get updateCheckFailed =>
      'تعذّر فحص التحديثات. تأكد من اتصالك بالإنترنت.';

  @override
  String get updateDialogTitle => 'إصدار جديد متوفر!';

  @override
  String updateCurrentCardLabel(String version) {
    return 'الإصدار الحالي: $version';
  }

  @override
  String updateNewCardLabel(String version) {
    return 'الإصدار الجديد: $version';
  }

  @override
  String get whatsNewTitle => 'ما الجديد في هذا الإصدار:';

  @override
  String get noChangelogProvided => 'تحسينات عامة في الأداء وإصلاحات للأخطاء.';

  @override
  String get updateNowBtn => 'تحديث الآن';

  @override
  String get releasePageBtn => 'صفحة الإصدار';

  @override
  String get laterBtn => 'لاحقاً';

  @override
  String get unableToOpenLink => 'تعذّر فتح الرابط';

  @override
  String get editBtn => 'تعديل';

  @override
  String get deleteBtn => 'حذف';

  @override
  String get saveChangesBtn => 'حفظ التعديلات';

  @override
  String get cancelBtn => 'إلغاء';

  @override
  String get editWordNoteTitle => 'تعديل الكلمة المحفوظة';

  @override
  String get addCustomWordTitle => 'إضافة كلمة جديدة';

  @override
  String get editCustomWordTitle => 'تعديل الكلمة';

  @override
  String get wordDeletedToast => 'تم الحذف';

  @override
  String get wordUpdatedToast => 'تم التعديل';

  @override
  String get phoneticOptionalHint => 'الرمز الصوتي (اختياري)';

  @override
  String get arabicPronOptionalHint => 'تقريب النطق بالعربية (اختياري)';

  @override
  String get whatsappSectionTitle => 'التواصل ومعلومات المصمم';

  @override
  String get whatsappContactTitle => 'مراسلة Iba عبر واتساب';

  @override
  String get whatsappMessageHint => 'اكتب رسالتك لإرسالها عبر واتساب...';

  @override
  String get sendWhatsappBtn => 'إرسال عبر واتساب';

  @override
  String get designerLabel => 'تصميم وتطوير المصمم';

  @override
  String get designerName => 'إبراهيم أسامة إبراهيم';

  @override
  String get vowelsLikeHarakatTitle =>
      'لماذا نشبّه الحروف المتحركة بحركات اللغة العربية؟';

  @override
  String get vowelsLikeHarakatDesc =>
      'مثل الفتحة والكسرة والضمة في العربية، الحروف (a e i o u) تشكّل صوت الحرف الساكن عند دمجها معه:';

  @override
  String get harakatTapToHear => 'اضغط على أي حرف أو مقطع لسماع النطق';

  @override
  String get letterSoundsSectionTitle => 'أصوات الحروف (وليس اسم الحرف)';

  @override
  String get letterSoundsSectionSubtitle => '26 صوتاً للقراءة · الصوت لا الاسم';

  @override
  String get letterSoundsRuleBanner =>
      'عند القراءة ننطق صوت الحرف داخل الكلمة وليس اسمه! مثلاً حرف C اسمه (سي) لكن صوته عند القراءة (كْ) مثل Cat، وحرف W اسمه (دبليو) لكن صوته (وْ) مثل Water.';

  @override
  String get notLetterNamePrefix => 'وليس اسمه';

  @override
  String get soundFocusLabel => 'الصوت عند القراءة';

  @override
  String get quickSoundGridTitle => 'اضغط على أي حرف لسماع صوته الحقيقي';

  @override
  String get soundTestPrompt => 'استمع إلى الصوت واختر الحرف المطابق:';

  @override
  String get errorNetwork => 'لا يوجد اتصال بالإنترنت';

  @override
  String get errorAudioPlayback => 'تعذّر تشغيل الصوت على هذا الجهاز';

  @override
  String get errorStorage => 'حدث خطأ في التخزين المحلي';

  @override
  String get errorUnknown => 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى.';
}
