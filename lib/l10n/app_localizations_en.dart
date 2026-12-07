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
  String get navSpeak => 'Speak';

  @override
  String get navDictionary => 'Dictionary';

  @override
  String get navSettings => 'Settings';

  @override
  String get learnerTitle => 'English Learner';

  @override
  String totalXpLabel(String xp) {
    return '$xp XP';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String xpRewardBadge(String xp) {
    return '+$xp XP';
  }

  @override
  String get categoriesTitle => 'Learning Sections';

  @override
  String get catWords => 'Words';

  @override
  String get catGrammar => 'Grammar';

  @override
  String get catPhrases => 'Phrases';

  @override
  String get catMyDictionary => 'My Dictionary';

  @override
  String get catAlphabetCompound => 'Letters & Digraphs';

  @override
  String get catPrepositions => 'Prepositions';

  @override
  String get catQuizzes => 'Quizzes';

  @override
  String get catVideoClips => 'Learn from Video Clips';

  @override
  String lessonsCountLabel(String count) {
    return '$count lessons';
  }

  @override
  String videosCountLabel(String count) {
    return '$count clips';
  }

  @override
  String get videoClipsTitle => 'Learn from Video Clips';

  @override
  String get videoPlaylistSubtitle =>
      'Audio-visual shadowing series · Frozen clips';

  @override
  String get searchVideosHint => 'Search video clips by number or title...';

  @override
  String get filterUnwatched => 'Unwatched';

  @override
  String get filterWatched => 'Watched';

  @override
  String get watchVideoBtn => 'Watch Video on YouTube';

  @override
  String get markAsWatchedBtn => 'Mark as Watched (+30 XP)';

  @override
  String get watchedBadge => 'Watched';

  @override
  String videoWatchedProgress(String watched, String total) {
    return '$watched of $total clips completed';
  }

  @override
  String get refreshPlaylistBtn => 'Refresh Playlist';

  @override
  String get playlistRefreshed => 'Playlist updated in Hive';

  @override
  String get videoShadowingTipsTitle => 'How to study this clip';

  @override
  String get videoShadowingTip1 =>
      '1. Listen carefully to each English line without reading first.';

  @override
  String get videoShadowingTip2 =>
      '2. Repeat aloud immediately in the same rhythm (shadowing).';

  @override
  String get videoShadowingTip3 =>
      '3. Practice key words below offline using Hive audio.';

  @override
  String get videoNotesSectionTitle => 'Saved Words from This Clip';

  @override
  String get videoWordEnHint => 'English word or phrase from video...';

  @override
  String get videoMeaningArHint => 'Arabic meaning or note (optional)...';

  @override
  String get saveVideoWordBtn => 'Save to Study Reference';

  @override
  String get videoStudyRefTitle => 'Video Study Reference';

  @override
  String get noSavedVideoWordsYet =>
      'No words saved for this clip yet. Add words while watching!';

  @override
  String get wordSavedToast => 'Saved to study reference';

  @override
  String savedWordsCountLabel(String count) {
    return '$count saved words';
  }

  @override
  String get phonicsHubTitle => 'Phonics & Reading Path';

  @override
  String get phonicsHubSubtitle =>
      '10 progressive levels from A-Z to full sentence reading';

  @override
  String get catPhonicsSystem => 'Phonics & Reading';

  @override
  String get phonicsLevelsCount => '10 levels';

  @override
  String levelLabel(int num) {
    return 'Level $num';
  }

  @override
  String get levelLockedMsg =>
      'Complete the previous level to unlock this level';

  @override
  String get completeLevelBtn => 'Complete Level';

  @override
  String get levelCompletedBadge => 'Completed';

  @override
  String get slowAudioLabel => 'Slow Speed (Beginners)';

  @override
  String get normalAudioLabel => 'Normal Speed';

  @override
  String get repeatListenBtn => 'Repeat';

  @override
  String get letterNameLabel => 'Letter Name';

  @override
  String get letterSoundLabel => 'Letter Sound';

  @override
  String get howToPronounceLabel => 'How to pronounce';

  @override
  String get arabicApproxLabel => 'Arabic approximation';

  @override
  String get exampleWordLabel => 'Example word';

  @override
  String get vowelsLessonTitle => 'Vowels (A · E · I · O · U)';

  @override
  String get shortVowelLabel => 'Short Vowel';

  @override
  String get longVowelLabel => 'Long Vowel';

  @override
  String get consonantsLessonTitle => 'Consonants & Sounds';

  @override
  String get blendingTitle => 'Phonics Blending Board';

  @override
  String get blendingSubtitle =>
      'Tap a consonant and a vowel to hear the blended syllable';

  @override
  String get consonantColorLabel => 'Consonant';

  @override
  String get vowelColorLabel => 'Vowel';

  @override
  String get blendingNote =>
      'Note: This board plays the real English phoneme blend. Some syllables (like BA or FE) are sound patterns used inside words rather than standalone words.';

  @override
  String get wordsWithPatternLabel => 'Words using this pattern';

  @override
  String get wordBuildingTitle => 'Word Building';

  @override
  String get wordBuildingSubtitle =>
      'Blend individual letter sounds into complete words';

  @override
  String get playStepByStepBtn => 'Blend Step by Step';

  @override
  String get buildYourWordLabel => 'Tap letters in order to build the word:';

  @override
  String get resetWordBtn => 'Reset';

  @override
  String get wordReadingTitle => 'Word Reading Practice';

  @override
  String get sentenceReadingTitle => 'Sentence Reading Practice';

  @override
  String get phonicsQuizTitle => 'Phonics Interactive Exercises';

  @override
  String get typeWhatYouHearHint => 'Type the word you heard...';

  @override
  String get checkAnswerBtn => 'Check Answer';

  @override
  String get fillMissingLetterPrompt => 'Choose the missing letter:';

  @override
  String get matchPicturePrompt => 'Choose the word matching the picture:';

  @override
  String get listenChooseLetterPrompt =>
      'Listen to the sound and choose the letter:';

  @override
  String get chooseSoundForLetterPrompt => 'Choose the sound of letter:';

  @override
  String get assembleSyllablePrompt => 'Build the syllable you hear:';

  @override
  String get distinguishSoundsPrompt => 'Listen and choose the matching word:';

  @override
  String get syncPhonicsContentBtn => 'Update Phonics Content';

  @override
  String get phonicsContentUpdated => 'Phonics content synced to Hive';

  @override
  String get speakStudioTitle => 'Pronunciation Studio';

  @override
  String get speakStudioSubtitle =>
      'Listen and compare US & UK pronunciation offline';

  @override
  String get typeWordToSpeakTitle => 'Type a word or sentence';

  @override
  String get typeWordToSpeakHint =>
      'Type an English word or sentence (e.g. beautiful, How are you?)';

  @override
  String get pronounceBtn => 'Pronounce';

  @override
  String get recentSpokenWords => 'Recently Pronounced';

  @override
  String get enterWordPrompt => 'Please type a word first';

  @override
  String get videoPlayingInApp => 'In-app Video Player';

  @override
  String get openInYoutubeBtn => 'Open in YouTube';

  @override
  String get videoOfflineNotice =>
      'Connect to the internet to stream the video inside the app. Practice phrases work offline.';

  @override
  String get speakCompareSoundsTitle => 'Sound Contrast Practice';

  @override
  String get speakChallengeTitle => 'Quick Listening Challenge';

  @override
  String get speakChallengePrompt =>
      'Listen to the word and pick what you heard:';

  @override
  String get speakNewChallengeBtn => 'Next Word';

  @override
  String get lesson5Title => 'Lesson 5 · Compound Letters (Digraphs)';

  @override
  String get lesson5Subtitle =>
      'Learn SH, CH, TH, PH, WH, CK, NG sounds & examples';

  @override
  String get lesson6Title => 'Lesson 6 · Negation in English';

  @override
  String get lesson6Subtitle =>
      'Negate sentences using not, don\'t, doesn\'t, didn\'t';

  @override
  String get affirmativeLabel => 'Affirmative';

  @override
  String get negativeLabel => 'Negative';

  @override
  String get negationRuleLabel => 'Negation Rule';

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
  String get refreshNotificationsBtn => 'Refresh Notifications';

  @override
  String get markAllReadBtn => 'Mark all as read';

  @override
  String get noNotificationsYet => 'No notifications yet';

  @override
  String get notificationsUpdated => 'Notifications updated';

  @override
  String get notificationsSyncSource => 'Synced from GitHub · Cached in Hive';

  @override
  String get openLinkBtn => 'Open Link';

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
      'Language and direction change immediately without restarting the app. Saved locally in Hive.';

  @override
  String get explanationLanguage => 'Explanation language';

  @override
  String get audioLanguage => 'Educational audio language';

  @override
  String get englishAccent => 'English pronunciation accent';

  @override
  String get speakerVoiceTitle => 'Speaker Voice (Female / Male)';

  @override
  String get femaleSpeakerLabel => 'Female';

  @override
  String get maleSpeakerLabel => 'Male';

  @override
  String get voiceFemaleCalm => 'Sarah · Calm Female';

  @override
  String get voiceFemaleClear => 'Lina · Clear Female';

  @override
  String get voiceMaleDeep => 'Omar · Deep Male';

  @override
  String get voiceMaleClear => 'Adam · Clear Male';

  @override
  String get previewVoiceBtn => 'Preview Voice';

  @override
  String get voicePreviewSample => 'Hello, welcome to Siraj!';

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
  String get editBtn => 'Edit';

  @override
  String get deleteBtn => 'Delete';

  @override
  String get saveChangesBtn => 'Save Changes';

  @override
  String get cancelBtn => 'Cancel';

  @override
  String get editWordNoteTitle => 'Edit Saved Word';

  @override
  String get addCustomWordTitle => 'Add New Word';

  @override
  String get editCustomWordTitle => 'Edit Word';

  @override
  String get wordDeletedToast => 'Deleted';

  @override
  String get wordUpdatedToast => 'Updated';

  @override
  String get phoneticOptionalHint => 'Phonetic (optional)';

  @override
  String get arabicPronOptionalHint => 'Arabic pronunciation (optional)';

  @override
  String get whatsappSectionTitle => 'Contact & Designer Info';

  @override
  String get whatsappContactTitle => 'Message Iba via WhatsApp';

  @override
  String get whatsappMessageHint => 'Type your message to send on WhatsApp...';

  @override
  String get sendWhatsappBtn => 'Send via WhatsApp';

  @override
  String get designerLabel => 'Designed & Developed by';

  @override
  String get designerName => 'Ibrahim Osama Ibrahim';

  @override
  String get vowelsLikeHarakatTitle =>
      'Why English Vowels Work Like Arabic Harakat';

  @override
  String get vowelsLikeHarakatDesc =>
      'Just like Fatha, Kasra, and Damma in Arabic, the vowels (a e i o u) give sound and shape to consonants:';

  @override
  String get harakatTapToHear => 'Tap any vowel or syllable to listen';

  @override
  String get letterSoundsSectionTitle => 'Letter Sounds (Not Names)';

  @override
  String get letterSoundsSectionSubtitle => '26 reading sounds · Sound vs Name';

  @override
  String get letterSoundsRuleBanner =>
      'When reading words, we use the letter\'s SOUND, not its name! For example, C sounds like /k/ (Cat), not \'See\', and W sounds like /w/ (Water), not \'Double-U\'.';

  @override
  String get notLetterNamePrefix => 'Not its name';

  @override
  String get soundFocusLabel => 'Reading Sound';

  @override
  String get quickSoundGridTitle => 'Tap any letter to hear its SOUND';

  @override
  String get soundTestPrompt =>
      'Listen to the sound and pick the matching letter:';

  @override
  String get errorNetwork => 'No internet connection';

  @override
  String get errorAudioPlayback => 'Unable to play audio on this device';

  @override
  String get errorStorage => 'Local storage error occurred';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';
}
