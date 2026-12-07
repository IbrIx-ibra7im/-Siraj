// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Siraj';

  @override
  String get brandTitle => 'سراج | Siraj';

  @override
  String get welcomeToUniMate => 'Welcome to Siraj';

  @override
  String get welcomeBilingual => 'أهلاً بك · Welcome';

  @override
  String deviceLanguageDetected(String language) {
    return 'Device language detected: $language';
  }

  @override
  String get arabicLabel => 'العربية';

  @override
  String get arabicSubtitle => 'Right-to-left interface (RTL)';

  @override
  String get englishLabel => 'English';

  @override
  String get englishSubtitle => 'Left-to-right interface (LTR)';

  @override
  String get continueBtn => 'Continue · متابعة';

  @override
  String get changeLanguageLaterHint =>
      'You can change the language later from Settings';

  @override
  String get rtlLabel => 'RTL';

  @override
  String get ltrLabel => 'LTR';

  @override
  String get currentLanguage => 'Current language';

  @override
  String get savedLocally => 'Saved locally';

  @override
  String get syncedToAccount => 'Synced to account';

  @override
  String get pendingSync => 'Pending sync';

  @override
  String get offlineMode => 'Offline Mode';

  @override
  String get onlineMode => 'Online';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncCompleted => 'Synced with cloud account';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Done';

  @override
  String get navHome => 'Home';

  @override
  String get navLessons => 'Lessons';

  @override
  String get navDictionary => 'Dictionary';

  @override
  String get navSettings => 'Settings';

  @override
  String get signInTitle => 'Sign In';

  @override
  String get signUpTitle => 'Create Account';

  @override
  String get emailLabel => 'Email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get displayNameLabel => 'Student name';

  @override
  String get signInBtn => 'Sign In';

  @override
  String get signUpBtn => 'Create Account';

  @override
  String get switchToSignUp => 'New to Siraj? Create an account';

  @override
  String get switchToSignIn => 'Already have an account? Sign in';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get signOutBtn => 'Sign Out';

  @override
  String get guestUser => 'Guest Student';

  @override
  String get invalidEmailError => 'Please enter a valid email address';

  @override
  String get passwordTooShortError => 'Password must be at least 6 characters';

  @override
  String get authRequiredFieldError => 'This field is required';

  @override
  String get authNetworkError =>
      'No internet connection. You can continue offline or as a guest.';

  @override
  String get authInvalidCredentialsError => 'Invalid email or password';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get accountSyncedNotice => 'Profile preferences loaded and synced';

  @override
  String dashboardGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get dashboardSubtitle => 'English Learning Companion';

  @override
  String get dailyGoalTitle => 'Daily Progress';

  @override
  String dailyProgressLabel(String percent) {
    return '$percent% of daily goal';
  }

  @override
  String get studyScheduleTitle => 'Study Schedule';

  @override
  String get weeklyStatsTitle => 'Weekly Activity';

  @override
  String get quickAccessLessons => 'Featured Lessons';

  @override
  String get offlineReadyTitle => 'Offline Hive Storage';

  @override
  String audioFilesCachedCount(String count) {
    return '$count audio files cached in Hive';
  }

  @override
  String get downloadAllAudio => 'Save All Audio Offline';

  @override
  String get downloadingAudio => 'Caching audio files in Hive...';

  @override
  String get audioPreloadComplete =>
      'All audio files saved to Hive for offline use';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get sampleNotificationReminderTitle => 'Daily Study Reminder';

  @override
  String get sampleNotificationReminderBody =>
      'Continue Lesson 3: Fruits and practice pronunciation.';

  @override
  String get sampleNotificationStreakTitle => 'Offline Ready';

  @override
  String get sampleNotificationStreakBody =>
      'Your lessons and audio files are stored locally in Hive.';

  @override
  String get completedLessonsCount => 'Lessons';

  @override
  String get wordsLearnedCount => 'Words';

  @override
  String get quizzesPassedCount => 'Quizzes';

  @override
  String get scheduleAlphabet => 'English Alphabet (Aa - Zz)';

  @override
  String get scheduleTemplates => 'Core Words, Verbs & Phrases';

  @override
  String get scheduleFruits => 'Fruits & Tap-to-Translate';

  @override
  String get scheduleSilentLetters => 'Silent Letters & Rules';

  @override
  String get daySat => 'Sat';

  @override
  String get daySun => 'Sun';

  @override
  String get dayMon => 'Mon';

  @override
  String get dayTue => 'Tue';

  @override
  String get dayWed => 'Wed';

  @override
  String get dayThu => 'Thu';

  @override
  String get dayFri => 'Fri';

  @override
  String get lessonsTitle => 'Lessons';

  @override
  String lessonProgress(int current, int total) {
    return 'Lesson $current of $total';
  }

  @override
  String get explanationTitle => 'Explanation';

  @override
  String get arabicLangOption => 'العربية';

  @override
  String get englishLangOption => 'English';

  @override
  String get usAccentBtn => 'US';

  @override
  String get ukAccentBtn => 'UK';

  @override
  String get showTranslation => 'Show translation';

  @override
  String get hideTranslation => 'Hide translation';

  @override
  String get showPronunciation => 'Show pronunciation';

  @override
  String get hidePronunciation => 'Hide pronunciation';

  @override
  String get startExercise => 'Start exercise';

  @override
  String get practiceMode => 'Practice Mode';

  @override
  String get practiceModeDesc =>
      'Hide meanings to test yourself and count toward daily progress';

  @override
  String get tapWordHint => 'Tap any word to see its Arabic meaning.';

  @override
  String get wordMeaningTitle => 'Word Meaning';

  @override
  String get listenBtn => 'Listen';

  @override
  String get noTranslationFound => 'No translation found';

  @override
  String get readExplanationAloud => 'Read explanation aloud';

  @override
  String get audioSavedInHive => 'Playing from Hive local audio cache';

  @override
  String get audioSynthesizedOffline =>
      'Offline audio generated & saved to Hive';

  @override
  String get audioTtsFallback => 'Playing via device speech engine';

  @override
  String get cacheAudioBtn => 'Save audio in Hive';

  @override
  String get lesson1Title => 'Lesson 1 · English Alphabet';

  @override
  String get lesson1Subtitle => 'Capital & small shapes for every letter';

  @override
  String get tabTwoShapes => 'Shapes';

  @override
  String get tabLetters => 'Letters';

  @override
  String get tabBP => 'B - P';

  @override
  String get tabCapital => 'Capital';

  @override
  String get tabReview => 'Review';

  @override
  String get everyLetterTwoShapes => 'Every English letter has two shapes!';

  @override
  String get alphabetNoteZ => 'Letter Zz: \"zee\" (US) / \"zed\" (UK)';

  @override
  String get bpComparisonTitle => 'Comparing P and B';

  @override
  String get bpComparisonDesc =>
      'Arabic does not have the /p/ sound. Practice distinguishing P (strong puff of air) from B (voiced).';

  @override
  String get bpAirTestHint =>
      'Tip: Hold a paper in front of your mouth — it moves with P (pen, park) and stays still with B (book, ball).';

  @override
  String get capitalRulesTitle => 'When to use Capital Letters';

  @override
  String get capitalRuleStart =>
      'At the beginning of every sentence (e.g., Today is sunny.)';

  @override
  String get capitalRuleProper =>
      'For proper nouns: names, cities, days (e.g., Ali, Cairo, Monday)';

  @override
  String get capitalRulePronounI => 'The pronoun \"I\" is always capitalized';

  @override
  String get matchUpperLower => 'Match capital with small letter';

  @override
  String get chooseArabicName => 'Choose the Arabic letter name';

  @override
  String get listenAndChoose => 'Listen and choose the letter';

  @override
  String get lesson2Title => 'Lesson 2 · Content Templates';

  @override
  String get lesson2Subtitle =>
      'Basic words, present/past verbs & common questions';

  @override
  String get templateBasicWordsTitle => 'Basic Words';

  @override
  String get templateVerbsTitle => 'Verbs: Present & Past';

  @override
  String get templatePhrasesTitle => 'Common Questions';

  @override
  String get filterAll => 'All';

  @override
  String get filterPronouns => 'Pronouns';

  @override
  String get filterVerbs => 'Verbs';

  @override
  String get filterPrepositions => 'Prepositions';

  @override
  String get presentColumn => 'Present';

  @override
  String get pastColumn => 'Past';

  @override
  String get revealMeaning => 'Tap to reveal meaning';

  @override
  String get selfTestCompleted =>
      'Self-test point recorded (+5% daily progress)';

  @override
  String get lesson3Title => 'Lesson 3 · Fruits';

  @override
  String get lesson3Subtitle =>
      'Common fruit names with pronunciation & examples';

  @override
  String get inlineQuizTitle => 'Quiz';

  @override
  String get inlineQuizQuestion => 'What is the Arabic for \"apple\"?';

  @override
  String get lesson4Title => 'Lesson 4 · Silent Letters';

  @override
  String get lesson4Subtitle => 'Letters written in words but not pronounced';

  @override
  String get ruleLabel => 'Rule';

  @override
  String get conditionLabel => 'Condition';

  @override
  String get reasonLabel => 'Reason';

  @override
  String get exceptionsLabel => 'Exceptions';

  @override
  String get examplesLabel => 'Examples';

  @override
  String get whySilentTitle => 'Why do silent letters exist?';

  @override
  String get rulesTableTitle => 'Rules & Exceptions';

  @override
  String get learnerNotesTitle => 'Learner Notes';

  @override
  String get learnerNote1 =>
      'Exceptions are common; always learn a word\'s pronunciation alongside its spelling.';

  @override
  String get learnerNote2 =>
      'In British English (UK), R after a vowel is usually silent (e.g., car, teacher), unlike American English (US).';

  @override
  String get learnerNote3 =>
      'Silent letters are defined by exact character index in data rather than guessing.';

  @override
  String get silentExerciseChooseLetter => 'Choose the silent letter';

  @override
  String get silentExerciseClassifyRule => 'Classify by rule (kn / wr / mb)';

  @override
  String get silentExerciseListenTap => 'Listen and tap the silent letter';

  @override
  String get testYourselfTitle => 'Test yourself';

  @override
  String get quizTitle => 'Exercise';

  @override
  String questionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get correctAnswer => 'Correct!';

  @override
  String get wrongAnswer => 'Not quite right';

  @override
  String get explanationLabel => 'Explanation';

  @override
  String get nextQuestion => 'Next Question';

  @override
  String get finishQuiz => 'Finish Exercise';

  @override
  String get quizScoreTitle => 'Exercise Complete';

  @override
  String quizScoreResult(int score, int total) {
    return 'Score: $score of $total';
  }

  @override
  String get playAgain => 'Practice Again';

  @override
  String get dictionaryTitle => 'English-Arabic Dictionary';

  @override
  String get searchWordHint =>
      'Type an English word (e.g. apple, knife, go)...';

  @override
  String get lookupPipelineTitle => 'Lookup Status';

  @override
  String lookupStepNormalized(String word) {
    return 'Normalized query: $word';
  }

  @override
  String get lookupStepHive => 'Found locally in Hive cache';

  @override
  String get lookupStepSupabase => 'Fetched from Supabase & cached in Hive';

  @override
  String get lookupStepNotFound => 'Not found in Hive or Supabase';

  @override
  String get offlineDictionaryReady =>
      'Works offline using Hive local vocabulary storage';

  @override
  String get allVocabulary => 'Stored Vocabulary';

  @override
  String get clearSearch => 'Clear';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguagePath => 'Settings › Language';

  @override
  String get settingsAudioPath => 'Settings › Audio & Language';

  @override
  String get appLanguage => 'App language';

  @override
  String get instantSwitchTitle => 'Instant switch';

  @override
  String get instantSwitchDesc =>
      'Language and direction change immediately without restarting the app. Saved locally in Hive and synced to your account.';

  @override
  String get explanationLanguage => 'Explanation language';

  @override
  String get audioLanguage => 'Educational audio language';

  @override
  String get englishAccent => 'English pronunciation accent';

  @override
  String get readArabicExplanationTitle => 'Read Arabic explanation aloud';

  @override
  String get readArabicExplanationDesc =>
      'Available via listen button in each lesson when needed.';

  @override
  String get enabledLabel => 'Enabled';

  @override
  String get disabledLabel => 'Disabled';

  @override
  String get hiveOfflineStorageTitle => 'Hive Local Database & Audio Cache';

  @override
  String hiveCachedLessons(String count) {
    return 'Cached lessons: $count';
  }

  @override
  String hiveCachedVocab(String count) {
    return 'Cached vocabulary items: $count';
  }

  @override
  String hiveCachedAudio(String count) {
    return 'Audio files in Hive: $count';
  }

  @override
  String hiveStorageSize(String kb) {
    return 'Audio storage size: $kb KB';
  }

  @override
  String get simulateOfflineMode =>
      'Offline mode toggle (test without internet)';

  @override
  String get simulateOfflineDesc =>
      'Force offline operation using only local Hive data and Hive audio files.';

  @override
  String get clearAudioCache => 'Clear Hive Audio Cache';

  @override
  String get audioCacheCleared => 'Hive audio cache cleared';

  @override
  String get accountSectionTitle => 'Account';

  @override
  String get settingsUpdatesTitle => 'App Updates';

  @override
  String currentVersionLabel(String version) {
    return 'Current version: $version';
  }

  @override
  String get autoCheckUpdatesTitle => 'Auto-check for updates on startup';

  @override
  String get autoCheckUpdatesDesc =>
      'Silently check GitHub Releases when opening the app.';

  @override
  String get checkForUpdatesNow => 'Check for updates now';

  @override
  String get checkingForUpdates => 'Checking for updates...';

  @override
  String appIsUpToDate(String version) {
    return 'You are on the latest version ($version)';
  }

  @override
  String get updateCheckFailed =>
      'Could not check for updates. Please verify your internet connection.';

  @override
  String get updateDialogTitle => 'New Version Available!';

  @override
  String updateCurrentCardLabel(String version) {
    return 'Current: $version';
  }

  @override
  String updateNewCardLabel(String version) {
    return 'New: $version';
  }

  @override
  String get whatsNewTitle => 'What\'s new in this version:';

  @override
  String get noChangelogProvided => 'Bug fixes and performance improvements.';

  @override
  String get updateNowBtn => 'Update Now';

  @override
  String get releasePageBtn => 'Release Page';

  @override
  String get laterBtn => 'Later';

  @override
  String get unableToOpenLink => 'Unable to open link';

  @override
  String get errorNetwork => 'No internet connection';

  @override
  String get errorAudioPlayback => 'Unable to play audio on this device';

  @override
  String get errorStorage => 'Local storage error occurred';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';
}
