import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Siraj'**
  String get appName;

  /// No description provided for @brandTitle.
  ///
  /// In en, this message translates to:
  /// **'سراج | Siraj'**
  String get brandTitle;

  /// No description provided for @welcomeToUniMate.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Siraj'**
  String get welcomeToUniMate;

  /// No description provided for @welcomeBilingual.
  ///
  /// In en, this message translates to:
  /// **'أهلاً بك · Welcome'**
  String get welcomeBilingual;

  /// No description provided for @deviceLanguageDetected.
  ///
  /// In en, this message translates to:
  /// **'Device language detected: {language}'**
  String deviceLanguageDetected(String language);

  /// No description provided for @arabicLabel.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabicLabel;

  /// No description provided for @arabicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Right-to-left interface (RTL)'**
  String get arabicSubtitle;

  /// No description provided for @englishLabel.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishLabel;

  /// No description provided for @englishSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Left-to-right interface (LTR)'**
  String get englishSubtitle;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue · متابعة'**
  String get continueBtn;

  /// No description provided for @changeLanguageLaterHint.
  ///
  /// In en, this message translates to:
  /// **'You can change the language later from Settings'**
  String get changeLanguageLaterHint;

  /// No description provided for @rtlLabel.
  ///
  /// In en, this message translates to:
  /// **'RTL'**
  String get rtlLabel;

  /// No description provided for @ltrLabel.
  ///
  /// In en, this message translates to:
  /// **'LTR'**
  String get ltrLabel;

  /// No description provided for @currentLanguage.
  ///
  /// In en, this message translates to:
  /// **'Current language'**
  String get currentLanguage;

  /// No description provided for @savedLocally.
  ///
  /// In en, this message translates to:
  /// **'Saved locally'**
  String get savedLocally;

  /// No description provided for @syncedToAccount.
  ///
  /// In en, this message translates to:
  /// **'Synced to account'**
  String get syncedToAccount;

  /// No description provided for @pendingSync.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get pendingSync;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode'**
  String get offlineMode;

  /// No description provided for @onlineMode.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineMode;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncCompleted.
  ///
  /// In en, this message translates to:
  /// **'Synced with cloud account'**
  String get syncCompleted;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get navLessons;

  /// No description provided for @navSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get navSpeak;

  /// No description provided for @navDictionary.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get navDictionary;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @learnerTitle.
  ///
  /// In en, this message translates to:
  /// **'English Learner'**
  String get learnerTitle;

  /// No description provided for @totalXpLabel.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String totalXpLabel(String xp);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(String minutes);

  /// No description provided for @xpRewardBadge.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String xpRewardBadge(String xp);

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning Sections'**
  String get categoriesTitle;

  /// No description provided for @catWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get catWords;

  /// No description provided for @catGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get catGrammar;

  /// No description provided for @catPhrases.
  ///
  /// In en, this message translates to:
  /// **'Phrases'**
  String get catPhrases;

  /// No description provided for @catMyDictionary.
  ///
  /// In en, this message translates to:
  /// **'My Dictionary'**
  String get catMyDictionary;

  /// No description provided for @catAlphabetCompound.
  ///
  /// In en, this message translates to:
  /// **'Letters & Digraphs'**
  String get catAlphabetCompound;

  /// No description provided for @catPrepositions.
  ///
  /// In en, this message translates to:
  /// **'Prepositions'**
  String get catPrepositions;

  /// No description provided for @catQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get catQuizzes;

  /// No description provided for @catVideoClips.
  ///
  /// In en, this message translates to:
  /// **'Learn from Video Clips'**
  String get catVideoClips;

  /// No description provided for @lessonsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} lessons'**
  String lessonsCountLabel(String count);

  /// No description provided for @videosCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} clips'**
  String videosCountLabel(String count);

  /// No description provided for @videoClipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn from Video Clips'**
  String get videoClipsTitle;

  /// No description provided for @videoPlaylistSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Audio-visual shadowing series · Frozen clips'**
  String get videoPlaylistSubtitle;

  /// No description provided for @searchVideosHint.
  ///
  /// In en, this message translates to:
  /// **'Search video clips by number or title...'**
  String get searchVideosHint;

  /// No description provided for @filterUnwatched.
  ///
  /// In en, this message translates to:
  /// **'Unwatched'**
  String get filterUnwatched;

  /// No description provided for @filterWatched.
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get filterWatched;

  /// No description provided for @watchVideoBtn.
  ///
  /// In en, this message translates to:
  /// **'Watch Video on YouTube'**
  String get watchVideoBtn;

  /// No description provided for @markAsWatchedBtn.
  ///
  /// In en, this message translates to:
  /// **'Mark as Watched (+30 XP)'**
  String get markAsWatchedBtn;

  /// No description provided for @watchedBadge.
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get watchedBadge;

  /// No description provided for @videoWatchedProgress.
  ///
  /// In en, this message translates to:
  /// **'{watched} of {total} clips completed'**
  String videoWatchedProgress(String watched, String total);

  /// No description provided for @refreshPlaylistBtn.
  ///
  /// In en, this message translates to:
  /// **'Refresh Playlist'**
  String get refreshPlaylistBtn;

  /// No description provided for @playlistRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Playlist updated in Hive'**
  String get playlistRefreshed;

  /// No description provided for @videoShadowingTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'How to study this clip'**
  String get videoShadowingTipsTitle;

  /// No description provided for @videoShadowingTip1.
  ///
  /// In en, this message translates to:
  /// **'1. Listen carefully to each English line without reading first.'**
  String get videoShadowingTip1;

  /// No description provided for @videoShadowingTip2.
  ///
  /// In en, this message translates to:
  /// **'2. Repeat aloud immediately in the same rhythm (shadowing).'**
  String get videoShadowingTip2;

  /// No description provided for @videoShadowingTip3.
  ///
  /// In en, this message translates to:
  /// **'3. Practice key words below offline using Hive audio.'**
  String get videoShadowingTip3;

  /// No description provided for @videoNotesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Words from This Clip'**
  String get videoNotesSectionTitle;

  /// No description provided for @videoWordEnHint.
  ///
  /// In en, this message translates to:
  /// **'English word or phrase from video...'**
  String get videoWordEnHint;

  /// No description provided for @videoMeaningArHint.
  ///
  /// In en, this message translates to:
  /// **'Arabic meaning or note (optional)...'**
  String get videoMeaningArHint;

  /// No description provided for @saveVideoWordBtn.
  ///
  /// In en, this message translates to:
  /// **'Save to Study Reference'**
  String get saveVideoWordBtn;

  /// No description provided for @videoStudyRefTitle.
  ///
  /// In en, this message translates to:
  /// **'Video Study Reference'**
  String get videoStudyRefTitle;

  /// No description provided for @noSavedVideoWordsYet.
  ///
  /// In en, this message translates to:
  /// **'No words saved for this clip yet. Add words while watching!'**
  String get noSavedVideoWordsYet;

  /// No description provided for @wordSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved to study reference'**
  String get wordSavedToast;

  /// No description provided for @savedWordsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} saved words'**
  String savedWordsCountLabel(String count);

  /// No description provided for @phonicsHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Phonics & Reading Path'**
  String get phonicsHubTitle;

  /// No description provided for @phonicsHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'10 progressive levels from A-Z to full sentence reading'**
  String get phonicsHubSubtitle;

  /// No description provided for @catPhonicsSystem.
  ///
  /// In en, this message translates to:
  /// **'Phonics & Reading'**
  String get catPhonicsSystem;

  /// No description provided for @phonicsLevelsCount.
  ///
  /// In en, this message translates to:
  /// **'10 levels'**
  String get phonicsLevelsCount;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {num}'**
  String levelLabel(int num);

  /// No description provided for @levelLockedMsg.
  ///
  /// In en, this message translates to:
  /// **'Complete the previous level to unlock this level'**
  String get levelLockedMsg;

  /// No description provided for @completeLevelBtn.
  ///
  /// In en, this message translates to:
  /// **'Complete Level'**
  String get completeLevelBtn;

  /// No description provided for @levelCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get levelCompletedBadge;

  /// No description provided for @slowAudioLabel.
  ///
  /// In en, this message translates to:
  /// **'Slow Speed (Beginners)'**
  String get slowAudioLabel;

  /// No description provided for @normalAudioLabel.
  ///
  /// In en, this message translates to:
  /// **'Normal Speed'**
  String get normalAudioLabel;

  /// No description provided for @repeatListenBtn.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeatListenBtn;

  /// No description provided for @letterNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Letter Name'**
  String get letterNameLabel;

  /// No description provided for @letterSoundLabel.
  ///
  /// In en, this message translates to:
  /// **'Letter Sound'**
  String get letterSoundLabel;

  /// No description provided for @howToPronounceLabel.
  ///
  /// In en, this message translates to:
  /// **'How to pronounce'**
  String get howToPronounceLabel;

  /// No description provided for @arabicApproxLabel.
  ///
  /// In en, this message translates to:
  /// **'Arabic approximation'**
  String get arabicApproxLabel;

  /// No description provided for @exampleWordLabel.
  ///
  /// In en, this message translates to:
  /// **'Example word'**
  String get exampleWordLabel;

  /// No description provided for @vowelsLessonTitle.
  ///
  /// In en, this message translates to:
  /// **'Vowels (A · E · I · O · U)'**
  String get vowelsLessonTitle;

  /// No description provided for @shortVowelLabel.
  ///
  /// In en, this message translates to:
  /// **'Short Vowel'**
  String get shortVowelLabel;

  /// No description provided for @longVowelLabel.
  ///
  /// In en, this message translates to:
  /// **'Long Vowel'**
  String get longVowelLabel;

  /// No description provided for @consonantsLessonTitle.
  ///
  /// In en, this message translates to:
  /// **'Consonants & Sounds'**
  String get consonantsLessonTitle;

  /// No description provided for @blendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Phonics Blending Board'**
  String get blendingTitle;

  /// No description provided for @blendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a consonant and a vowel to hear the blended syllable'**
  String get blendingSubtitle;

  /// No description provided for @consonantColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Consonant'**
  String get consonantColorLabel;

  /// No description provided for @vowelColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Vowel'**
  String get vowelColorLabel;

  /// No description provided for @blendingNote.
  ///
  /// In en, this message translates to:
  /// **'Note: This board plays the real English phoneme blend. Some syllables (like BA or FE) are sound patterns used inside words rather than standalone words.'**
  String get blendingNote;

  /// No description provided for @wordsWithPatternLabel.
  ///
  /// In en, this message translates to:
  /// **'Words using this pattern'**
  String get wordsWithPatternLabel;

  /// No description provided for @wordBuildingTitle.
  ///
  /// In en, this message translates to:
  /// **'Word Building'**
  String get wordBuildingTitle;

  /// No description provided for @wordBuildingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Blend individual letter sounds into complete words'**
  String get wordBuildingSubtitle;

  /// No description provided for @playStepByStepBtn.
  ///
  /// In en, this message translates to:
  /// **'Blend Step by Step'**
  String get playStepByStepBtn;

  /// No description provided for @buildYourWordLabel.
  ///
  /// In en, this message translates to:
  /// **'Tap letters in order to build the word:'**
  String get buildYourWordLabel;

  /// No description provided for @resetWordBtn.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetWordBtn;

  /// No description provided for @wordReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Word Reading Practice'**
  String get wordReadingTitle;

  /// No description provided for @sentenceReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Sentence Reading Practice'**
  String get sentenceReadingTitle;

  /// No description provided for @phonicsQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Phonics Interactive Exercises'**
  String get phonicsQuizTitle;

  /// No description provided for @typeWhatYouHearHint.
  ///
  /// In en, this message translates to:
  /// **'Type the word you heard...'**
  String get typeWhatYouHearHint;

  /// No description provided for @checkAnswerBtn.
  ///
  /// In en, this message translates to:
  /// **'Check Answer'**
  String get checkAnswerBtn;

  /// No description provided for @fillMissingLetterPrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose the missing letter:'**
  String get fillMissingLetterPrompt;

  /// No description provided for @matchPicturePrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose the word matching the picture:'**
  String get matchPicturePrompt;

  /// No description provided for @listenChooseLetterPrompt.
  ///
  /// In en, this message translates to:
  /// **'Listen to the sound and choose the letter:'**
  String get listenChooseLetterPrompt;

  /// No description provided for @chooseSoundForLetterPrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose the sound of letter:'**
  String get chooseSoundForLetterPrompt;

  /// No description provided for @assembleSyllablePrompt.
  ///
  /// In en, this message translates to:
  /// **'Build the syllable you hear:'**
  String get assembleSyllablePrompt;

  /// No description provided for @distinguishSoundsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Listen and choose the matching word:'**
  String get distinguishSoundsPrompt;

  /// No description provided for @syncPhonicsContentBtn.
  ///
  /// In en, this message translates to:
  /// **'Update Phonics Content'**
  String get syncPhonicsContentBtn;

  /// No description provided for @phonicsContentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Phonics content synced to Hive'**
  String get phonicsContentUpdated;

  /// No description provided for @speakStudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Studio'**
  String get speakStudioTitle;

  /// No description provided for @speakStudioSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Listen and compare US & UK pronunciation offline'**
  String get speakStudioSubtitle;

  /// No description provided for @typeWordToSpeakTitle.
  ///
  /// In en, this message translates to:
  /// **'Type a word or sentence'**
  String get typeWordToSpeakTitle;

  /// No description provided for @typeWordToSpeakHint.
  ///
  /// In en, this message translates to:
  /// **'Type an English word or sentence (e.g. beautiful, How are you?)'**
  String get typeWordToSpeakHint;

  /// No description provided for @pronounceBtn.
  ///
  /// In en, this message translates to:
  /// **'Pronounce'**
  String get pronounceBtn;

  /// No description provided for @recentSpokenWords.
  ///
  /// In en, this message translates to:
  /// **'Recently Pronounced'**
  String get recentSpokenWords;

  /// No description provided for @enterWordPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please type a word first'**
  String get enterWordPrompt;

  /// No description provided for @videoPlayingInApp.
  ///
  /// In en, this message translates to:
  /// **'In-app Video Player'**
  String get videoPlayingInApp;

  /// No description provided for @openInYoutubeBtn.
  ///
  /// In en, this message translates to:
  /// **'Open in YouTube'**
  String get openInYoutubeBtn;

  /// No description provided for @videoOfflineNotice.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to stream the video inside the app. Practice phrases work offline.'**
  String get videoOfflineNotice;

  /// No description provided for @speakCompareSoundsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sound Contrast Practice'**
  String get speakCompareSoundsTitle;

  /// No description provided for @speakChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Listening Challenge'**
  String get speakChallengeTitle;

  /// No description provided for @speakChallengePrompt.
  ///
  /// In en, this message translates to:
  /// **'Listen to the word and pick what you heard:'**
  String get speakChallengePrompt;

  /// No description provided for @speakNewChallengeBtn.
  ///
  /// In en, this message translates to:
  /// **'Next Word'**
  String get speakNewChallengeBtn;

  /// No description provided for @lesson5Title.
  ///
  /// In en, this message translates to:
  /// **'Lesson 5 · Compound Letters (Digraphs)'**
  String get lesson5Title;

  /// No description provided for @lesson5Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn SH, CH, TH, PH, WH, CK, NG sounds & examples'**
  String get lesson5Subtitle;

  /// No description provided for @lesson6Title.
  ///
  /// In en, this message translates to:
  /// **'Lesson 6 · Negation in English'**
  String get lesson6Title;

  /// No description provided for @lesson6Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Negate sentences using not, don\'t, doesn\'t, didn\'t'**
  String get lesson6Subtitle;

  /// No description provided for @affirmativeLabel.
  ///
  /// In en, this message translates to:
  /// **'Affirmative'**
  String get affirmativeLabel;

  /// No description provided for @negativeLabel.
  ///
  /// In en, this message translates to:
  /// **'Negative'**
  String get negativeLabel;

  /// No description provided for @negationRuleLabel.
  ///
  /// In en, this message translates to:
  /// **'Negation Rule'**
  String get negationRuleLabel;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInTitle;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get signUpTitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @displayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Student name'**
  String get displayNameLabel;

  /// No description provided for @signInBtn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInBtn;

  /// No description provided for @signUpBtn.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get signUpBtn;

  /// No description provided for @switchToSignUp.
  ///
  /// In en, this message translates to:
  /// **'New to Siraj? Create an account'**
  String get switchToSignUp;

  /// No description provided for @switchToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get switchToSignIn;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @signOutBtn.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOutBtn;

  /// No description provided for @guestUser.
  ///
  /// In en, this message translates to:
  /// **'Guest Student'**
  String get guestUser;

  /// No description provided for @invalidEmailError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get invalidEmailError;

  /// No description provided for @passwordTooShortError.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShortError;

  /// No description provided for @authRequiredFieldError.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get authRequiredFieldError;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. You can continue offline or as a guest.'**
  String get authNetworkError;

  /// No description provided for @authInvalidCredentialsError.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password'**
  String get authInvalidCredentialsError;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(String name);

  /// No description provided for @accountSyncedNotice.
  ///
  /// In en, this message translates to:
  /// **'Profile preferences loaded and synced'**
  String get accountSyncedNotice;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String dashboardGreeting(String name);

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'English Learning Companion'**
  String get dashboardSubtitle;

  /// No description provided for @dailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Progress'**
  String get dailyGoalTitle;

  /// No description provided for @dailyProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of daily goal'**
  String dailyProgressLabel(String percent);

  /// No description provided for @studyScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Study Schedule'**
  String get studyScheduleTitle;

  /// No description provided for @weeklyStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Activity'**
  String get weeklyStatsTitle;

  /// No description provided for @quickAccessLessons.
  ///
  /// In en, this message translates to:
  /// **'Featured Lessons'**
  String get quickAccessLessons;

  /// No description provided for @offlineReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Hive Storage'**
  String get offlineReadyTitle;

  /// No description provided for @audioFilesCachedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} audio files cached in Hive'**
  String audioFilesCachedCount(String count);

  /// No description provided for @downloadAllAudio.
  ///
  /// In en, this message translates to:
  /// **'Save All Audio Offline'**
  String get downloadAllAudio;

  /// No description provided for @downloadingAudio.
  ///
  /// In en, this message translates to:
  /// **'Caching audio files in Hive...'**
  String get downloadingAudio;

  /// No description provided for @audioPreloadComplete.
  ///
  /// In en, this message translates to:
  /// **'All audio files saved to Hive for offline use'**
  String get audioPreloadComplete;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @refreshNotificationsBtn.
  ///
  /// In en, this message translates to:
  /// **'Refresh Notifications'**
  String get refreshNotificationsBtn;

  /// No description provided for @markAllReadBtn.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllReadBtn;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotificationsYet;

  /// No description provided for @notificationsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Notifications updated'**
  String get notificationsUpdated;

  /// No description provided for @notificationsSyncSource.
  ///
  /// In en, this message translates to:
  /// **'Synced from GitHub · Cached in Hive'**
  String get notificationsSyncSource;

  /// No description provided for @openLinkBtn.
  ///
  /// In en, this message translates to:
  /// **'Open Link'**
  String get openLinkBtn;

  /// No description provided for @sampleNotificationReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Study Reminder'**
  String get sampleNotificationReminderTitle;

  /// No description provided for @sampleNotificationReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Continue Lesson 3: Fruits and practice pronunciation.'**
  String get sampleNotificationReminderBody;

  /// No description provided for @sampleNotificationStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Ready'**
  String get sampleNotificationStreakTitle;

  /// No description provided for @sampleNotificationStreakBody.
  ///
  /// In en, this message translates to:
  /// **'Your lessons and audio files are stored locally in Hive.'**
  String get sampleNotificationStreakBody;

  /// No description provided for @completedLessonsCount.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get completedLessonsCount;

  /// No description provided for @wordsLearnedCount.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get wordsLearnedCount;

  /// No description provided for @quizzesPassedCount.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get quizzesPassedCount;

  /// No description provided for @scheduleAlphabet.
  ///
  /// In en, this message translates to:
  /// **'English Alphabet (Aa - Zz)'**
  String get scheduleAlphabet;

  /// No description provided for @scheduleTemplates.
  ///
  /// In en, this message translates to:
  /// **'Core Words, Verbs & Phrases'**
  String get scheduleTemplates;

  /// No description provided for @scheduleFruits.
  ///
  /// In en, this message translates to:
  /// **'Fruits & Tap-to-Translate'**
  String get scheduleFruits;

  /// No description provided for @scheduleSilentLetters.
  ///
  /// In en, this message translates to:
  /// **'Silent Letters & Rules'**
  String get scheduleSilentLetters;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get daySun;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get dayFri;

  /// No description provided for @lessonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessonsTitle;

  /// No description provided for @lessonProgress.
  ///
  /// In en, this message translates to:
  /// **'Lesson {current} of {total}'**
  String lessonProgress(int current, int total);

  /// No description provided for @explanationTitle.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get explanationTitle;

  /// No description provided for @arabicLangOption.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabicLangOption;

  /// No description provided for @englishLangOption.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishLangOption;

  /// No description provided for @usAccentBtn.
  ///
  /// In en, this message translates to:
  /// **'US'**
  String get usAccentBtn;

  /// No description provided for @ukAccentBtn.
  ///
  /// In en, this message translates to:
  /// **'UK'**
  String get ukAccentBtn;

  /// No description provided for @showTranslation.
  ///
  /// In en, this message translates to:
  /// **'Show translation'**
  String get showTranslation;

  /// No description provided for @hideTranslation.
  ///
  /// In en, this message translates to:
  /// **'Hide translation'**
  String get hideTranslation;

  /// No description provided for @showPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Show pronunciation'**
  String get showPronunciation;

  /// No description provided for @hidePronunciation.
  ///
  /// In en, this message translates to:
  /// **'Hide pronunciation'**
  String get hidePronunciation;

  /// No description provided for @startExercise.
  ///
  /// In en, this message translates to:
  /// **'Start exercise'**
  String get startExercise;

  /// No description provided for @practiceMode.
  ///
  /// In en, this message translates to:
  /// **'Practice Mode'**
  String get practiceMode;

  /// No description provided for @practiceModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Hide meanings to test yourself and count toward daily progress'**
  String get practiceModeDesc;

  /// No description provided for @tapWordHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any word to see its Arabic meaning.'**
  String get tapWordHint;

  /// No description provided for @wordMeaningTitle.
  ///
  /// In en, this message translates to:
  /// **'Word Meaning'**
  String get wordMeaningTitle;

  /// No description provided for @listenBtn.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listenBtn;

  /// No description provided for @noTranslationFound.
  ///
  /// In en, this message translates to:
  /// **'No translation found'**
  String get noTranslationFound;

  /// No description provided for @readExplanationAloud.
  ///
  /// In en, this message translates to:
  /// **'Read explanation aloud'**
  String get readExplanationAloud;

  /// No description provided for @audioSavedInHive.
  ///
  /// In en, this message translates to:
  /// **'Playing from Hive local audio cache'**
  String get audioSavedInHive;

  /// No description provided for @audioSynthesizedOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline audio generated & saved to Hive'**
  String get audioSynthesizedOffline;

  /// No description provided for @audioTtsFallback.
  ///
  /// In en, this message translates to:
  /// **'Playing via device speech engine'**
  String get audioTtsFallback;

  /// No description provided for @cacheAudioBtn.
  ///
  /// In en, this message translates to:
  /// **'Save audio in Hive'**
  String get cacheAudioBtn;

  /// No description provided for @lesson1Title.
  ///
  /// In en, this message translates to:
  /// **'Lesson 1 · English Alphabet'**
  String get lesson1Title;

  /// No description provided for @lesson1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Capital & small shapes for every letter'**
  String get lesson1Subtitle;

  /// No description provided for @tabTwoShapes.
  ///
  /// In en, this message translates to:
  /// **'Shapes'**
  String get tabTwoShapes;

  /// No description provided for @tabLetters.
  ///
  /// In en, this message translates to:
  /// **'Letters'**
  String get tabLetters;

  /// No description provided for @tabBP.
  ///
  /// In en, this message translates to:
  /// **'B - P'**
  String get tabBP;

  /// No description provided for @tabCapital.
  ///
  /// In en, this message translates to:
  /// **'Capital'**
  String get tabCapital;

  /// No description provided for @tabReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get tabReview;

  /// No description provided for @everyLetterTwoShapes.
  ///
  /// In en, this message translates to:
  /// **'Every English letter has two shapes!'**
  String get everyLetterTwoShapes;

  /// No description provided for @alphabetNoteZ.
  ///
  /// In en, this message translates to:
  /// **'Letter Zz: \"zee\" (US) / \"zed\" (UK)'**
  String get alphabetNoteZ;

  /// No description provided for @bpComparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Comparing P and B'**
  String get bpComparisonTitle;

  /// No description provided for @bpComparisonDesc.
  ///
  /// In en, this message translates to:
  /// **'Arabic does not have the /p/ sound. Practice distinguishing P (strong puff of air) from B (voiced).'**
  String get bpComparisonDesc;

  /// No description provided for @bpAirTestHint.
  ///
  /// In en, this message translates to:
  /// **'Tip: Hold a paper in front of your mouth — it moves with P (pen, park) and stays still with B (book, ball).'**
  String get bpAirTestHint;

  /// No description provided for @capitalRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'When to use Capital Letters'**
  String get capitalRulesTitle;

  /// No description provided for @capitalRuleStart.
  ///
  /// In en, this message translates to:
  /// **'At the beginning of every sentence (e.g., Today is sunny.)'**
  String get capitalRuleStart;

  /// No description provided for @capitalRuleProper.
  ///
  /// In en, this message translates to:
  /// **'For proper nouns: names, cities, days (e.g., Ali, Cairo, Monday)'**
  String get capitalRuleProper;

  /// No description provided for @capitalRulePronounI.
  ///
  /// In en, this message translates to:
  /// **'The pronoun \"I\" is always capitalized'**
  String get capitalRulePronounI;

  /// No description provided for @matchUpperLower.
  ///
  /// In en, this message translates to:
  /// **'Match capital with small letter'**
  String get matchUpperLower;

  /// No description provided for @chooseArabicName.
  ///
  /// In en, this message translates to:
  /// **'Choose the Arabic letter name'**
  String get chooseArabicName;

  /// No description provided for @listenAndChoose.
  ///
  /// In en, this message translates to:
  /// **'Listen and choose the letter'**
  String get listenAndChoose;

  /// No description provided for @lesson2Title.
  ///
  /// In en, this message translates to:
  /// **'Lesson 2 · Content Templates'**
  String get lesson2Title;

  /// No description provided for @lesson2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Basic words, present/past verbs & common questions'**
  String get lesson2Subtitle;

  /// No description provided for @templateBasicWordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Basic Words'**
  String get templateBasicWordsTitle;

  /// No description provided for @templateVerbsTitle.
  ///
  /// In en, this message translates to:
  /// **'Verbs: Present & Past'**
  String get templateVerbsTitle;

  /// No description provided for @templatePhrasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Common Questions'**
  String get templatePhrasesTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterPronouns.
  ///
  /// In en, this message translates to:
  /// **'Pronouns'**
  String get filterPronouns;

  /// No description provided for @filterVerbs.
  ///
  /// In en, this message translates to:
  /// **'Verbs'**
  String get filterVerbs;

  /// No description provided for @filterPrepositions.
  ///
  /// In en, this message translates to:
  /// **'Prepositions'**
  String get filterPrepositions;

  /// No description provided for @presentColumn.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get presentColumn;

  /// No description provided for @pastColumn.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get pastColumn;

  /// No description provided for @revealMeaning.
  ///
  /// In en, this message translates to:
  /// **'Tap to reveal meaning'**
  String get revealMeaning;

  /// No description provided for @selfTestCompleted.
  ///
  /// In en, this message translates to:
  /// **'Self-test point recorded (+5% daily progress)'**
  String get selfTestCompleted;

  /// No description provided for @lesson3Title.
  ///
  /// In en, this message translates to:
  /// **'Lesson 3 · Fruits'**
  String get lesson3Title;

  /// No description provided for @lesson3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Common fruit names with pronunciation & examples'**
  String get lesson3Subtitle;

  /// No description provided for @inlineQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get inlineQuizTitle;

  /// No description provided for @inlineQuizQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is the Arabic for \"apple\"?'**
  String get inlineQuizQuestion;

  /// No description provided for @lesson4Title.
  ///
  /// In en, this message translates to:
  /// **'Lesson 4 · Silent Letters'**
  String get lesson4Title;

  /// No description provided for @lesson4Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Letters written in words but not pronounced'**
  String get lesson4Subtitle;

  /// No description provided for @ruleLabel.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get ruleLabel;

  /// No description provided for @conditionLabel.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get conditionLabel;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reasonLabel;

  /// No description provided for @exceptionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Exceptions'**
  String get exceptionsLabel;

  /// No description provided for @examplesLabel.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get examplesLabel;

  /// No description provided for @whySilentTitle.
  ///
  /// In en, this message translates to:
  /// **'Why do silent letters exist?'**
  String get whySilentTitle;

  /// No description provided for @rulesTableTitle.
  ///
  /// In en, this message translates to:
  /// **'Rules & Exceptions'**
  String get rulesTableTitle;

  /// No description provided for @learnerNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Learner Notes'**
  String get learnerNotesTitle;

  /// No description provided for @learnerNote1.
  ///
  /// In en, this message translates to:
  /// **'Exceptions are common; always learn a word\'s pronunciation alongside its spelling.'**
  String get learnerNote1;

  /// No description provided for @learnerNote2.
  ///
  /// In en, this message translates to:
  /// **'In British English (UK), R after a vowel is usually silent (e.g., car, teacher), unlike American English (US).'**
  String get learnerNote2;

  /// No description provided for @learnerNote3.
  ///
  /// In en, this message translates to:
  /// **'Silent letters are defined by exact character index in data rather than guessing.'**
  String get learnerNote3;

  /// No description provided for @silentExerciseChooseLetter.
  ///
  /// In en, this message translates to:
  /// **'Choose the silent letter'**
  String get silentExerciseChooseLetter;

  /// No description provided for @silentExerciseClassifyRule.
  ///
  /// In en, this message translates to:
  /// **'Classify by rule (kn / wr / mb)'**
  String get silentExerciseClassifyRule;

  /// No description provided for @silentExerciseListenTap.
  ///
  /// In en, this message translates to:
  /// **'Listen and tap the silent letter'**
  String get silentExerciseListenTap;

  /// No description provided for @testYourselfTitle.
  ///
  /// In en, this message translates to:
  /// **'Test yourself'**
  String get testYourselfTitle;

  /// No description provided for @quizTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get quizTitle;

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String questionProgress(int current, int total);

  /// No description provided for @correctAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get correctAnswer;

  /// No description provided for @wrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'Not quite right'**
  String get wrongAnswer;

  /// No description provided for @explanationLabel.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get explanationLabel;

  /// No description provided for @nextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next Question'**
  String get nextQuestion;

  /// No description provided for @finishQuiz.
  ///
  /// In en, this message translates to:
  /// **'Finish Exercise'**
  String get finishQuiz;

  /// No description provided for @quizScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercise Complete'**
  String get quizScoreTitle;

  /// No description provided for @quizScoreResult.
  ///
  /// In en, this message translates to:
  /// **'Score: {score} of {total}'**
  String quizScoreResult(int score, int total);

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Practice Again'**
  String get playAgain;

  /// No description provided for @dictionaryTitle.
  ///
  /// In en, this message translates to:
  /// **'English-Arabic Dictionary'**
  String get dictionaryTitle;

  /// No description provided for @searchWordHint.
  ///
  /// In en, this message translates to:
  /// **'Type an English word (e.g. apple, knife, go)...'**
  String get searchWordHint;

  /// No description provided for @lookupPipelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Lookup Status'**
  String get lookupPipelineTitle;

  /// No description provided for @lookupStepNormalized.
  ///
  /// In en, this message translates to:
  /// **'Normalized query: {word}'**
  String lookupStepNormalized(String word);

  /// No description provided for @lookupStepHive.
  ///
  /// In en, this message translates to:
  /// **'Found locally in Hive cache'**
  String get lookupStepHive;

  /// No description provided for @lookupStepSupabase.
  ///
  /// In en, this message translates to:
  /// **'Fetched from Supabase & cached in Hive'**
  String get lookupStepSupabase;

  /// No description provided for @lookupStepNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found in Hive or Supabase'**
  String get lookupStepNotFound;

  /// No description provided for @offlineDictionaryReady.
  ///
  /// In en, this message translates to:
  /// **'Works offline using Hive local vocabulary storage'**
  String get offlineDictionaryReady;

  /// No description provided for @allVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Stored Vocabulary'**
  String get allVocabulary;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearSearch;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguagePath.
  ///
  /// In en, this message translates to:
  /// **'Settings › Language'**
  String get settingsLanguagePath;

  /// No description provided for @settingsAudioPath.
  ///
  /// In en, this message translates to:
  /// **'Settings › Audio & Language'**
  String get settingsAudioPath;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @instantSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Instant switch'**
  String get instantSwitchTitle;

  /// No description provided for @instantSwitchDesc.
  ///
  /// In en, this message translates to:
  /// **'Language and direction change immediately without restarting the app. Saved locally in Hive.'**
  String get instantSwitchDesc;

  /// No description provided for @explanationLanguage.
  ///
  /// In en, this message translates to:
  /// **'Explanation language'**
  String get explanationLanguage;

  /// No description provided for @audioLanguage.
  ///
  /// In en, this message translates to:
  /// **'Educational audio language'**
  String get audioLanguage;

  /// No description provided for @englishAccent.
  ///
  /// In en, this message translates to:
  /// **'English pronunciation accent'**
  String get englishAccent;

  /// No description provided for @speakerVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Speaker Voice (Female / Male)'**
  String get speakerVoiceTitle;

  /// No description provided for @femaleSpeakerLabel.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get femaleSpeakerLabel;

  /// No description provided for @maleSpeakerLabel.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get maleSpeakerLabel;

  /// No description provided for @voiceFemaleCalm.
  ///
  /// In en, this message translates to:
  /// **'Sarah · Calm Female'**
  String get voiceFemaleCalm;

  /// No description provided for @voiceFemaleClear.
  ///
  /// In en, this message translates to:
  /// **'Lina · Clear Female'**
  String get voiceFemaleClear;

  /// No description provided for @voiceMaleDeep.
  ///
  /// In en, this message translates to:
  /// **'Omar · Deep Male'**
  String get voiceMaleDeep;

  /// No description provided for @voiceMaleClear.
  ///
  /// In en, this message translates to:
  /// **'Adam · Clear Male'**
  String get voiceMaleClear;

  /// No description provided for @previewVoiceBtn.
  ///
  /// In en, this message translates to:
  /// **'Preview Voice'**
  String get previewVoiceBtn;

  /// No description provided for @voicePreviewSample.
  ///
  /// In en, this message translates to:
  /// **'Hello, welcome to Siraj!'**
  String get voicePreviewSample;

  /// No description provided for @readArabicExplanationTitle.
  ///
  /// In en, this message translates to:
  /// **'Read Arabic explanation aloud'**
  String get readArabicExplanationTitle;

  /// No description provided for @readArabicExplanationDesc.
  ///
  /// In en, this message translates to:
  /// **'Available via listen button in each lesson when needed.'**
  String get readArabicExplanationDesc;

  /// No description provided for @enabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabledLabel;

  /// No description provided for @disabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabledLabel;

  /// No description provided for @hiveOfflineStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Hive Local Database & Audio Cache'**
  String get hiveOfflineStorageTitle;

  /// No description provided for @hiveCachedLessons.
  ///
  /// In en, this message translates to:
  /// **'Cached lessons: {count}'**
  String hiveCachedLessons(String count);

  /// No description provided for @hiveCachedVocab.
  ///
  /// In en, this message translates to:
  /// **'Cached vocabulary items: {count}'**
  String hiveCachedVocab(String count);

  /// No description provided for @hiveCachedAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio files in Hive: {count}'**
  String hiveCachedAudio(String count);

  /// No description provided for @hiveStorageSize.
  ///
  /// In en, this message translates to:
  /// **'Audio storage size: {kb} KB'**
  String hiveStorageSize(String kb);

  /// No description provided for @simulateOfflineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline mode toggle (test without internet)'**
  String get simulateOfflineMode;

  /// No description provided for @simulateOfflineDesc.
  ///
  /// In en, this message translates to:
  /// **'Force offline operation using only local Hive data and Hive audio files.'**
  String get simulateOfflineDesc;

  /// No description provided for @clearAudioCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Hive Audio Cache'**
  String get clearAudioCache;

  /// No description provided for @audioCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Hive audio cache cleared'**
  String get audioCacheCleared;

  /// No description provided for @accountSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSectionTitle;

  /// No description provided for @settingsUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'App Updates'**
  String get settingsUpdatesTitle;

  /// No description provided for @currentVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Current version: {version}'**
  String currentVersionLabel(String version);

  /// No description provided for @autoCheckUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-check for updates on startup'**
  String get autoCheckUpdatesTitle;

  /// No description provided for @autoCheckUpdatesDesc.
  ///
  /// In en, this message translates to:
  /// **'Silently check GitHub Releases when opening the app.'**
  String get autoCheckUpdatesDesc;

  /// No description provided for @checkForUpdatesNow.
  ///
  /// In en, this message translates to:
  /// **'Check for updates now'**
  String get checkForUpdatesNow;

  /// No description provided for @checkingForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates...'**
  String get checkingForUpdates;

  /// No description provided for @appIsUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You are on the latest version ({version})'**
  String appIsUpToDate(String version);

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check for updates. Please verify your internet connection.'**
  String get updateCheckFailed;

  /// No description provided for @updateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'New Version Available!'**
  String get updateDialogTitle;

  /// No description provided for @updateCurrentCardLabel.
  ///
  /// In en, this message translates to:
  /// **'Current: {version}'**
  String updateCurrentCardLabel(String version);

  /// No description provided for @updateNewCardLabel.
  ///
  /// In en, this message translates to:
  /// **'New: {version}'**
  String updateNewCardLabel(String version);

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s new in this version:'**
  String get whatsNewTitle;

  /// No description provided for @noChangelogProvided.
  ///
  /// In en, this message translates to:
  /// **'Bug fixes and performance improvements.'**
  String get noChangelogProvided;

  /// No description provided for @updateNowBtn.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get updateNowBtn;

  /// No description provided for @releasePageBtn.
  ///
  /// In en, this message translates to:
  /// **'Release Page'**
  String get releasePageBtn;

  /// No description provided for @laterBtn.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get laterBtn;

  /// No description provided for @unableToOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Unable to open link'**
  String get unableToOpenLink;

  /// No description provided for @editBtn.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editBtn;

  /// No description provided for @deleteBtn.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteBtn;

  /// No description provided for @saveChangesBtn.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChangesBtn;

  /// No description provided for @cancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelBtn;

  /// No description provided for @editWordNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Saved Word'**
  String get editWordNoteTitle;

  /// No description provided for @addCustomWordTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Word'**
  String get addCustomWordTitle;

  /// No description provided for @editCustomWordTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Word'**
  String get editCustomWordTitle;

  /// No description provided for @wordDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get wordDeletedToast;

  /// No description provided for @wordUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get wordUpdatedToast;

  /// No description provided for @phoneticOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Phonetic (optional)'**
  String get phoneticOptionalHint;

  /// No description provided for @arabicPronOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Arabic pronunciation (optional)'**
  String get arabicPronOptionalHint;

  /// No description provided for @whatsappSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact & Designer Info'**
  String get whatsappSectionTitle;

  /// No description provided for @whatsappContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Message Iba via WhatsApp'**
  String get whatsappContactTitle;

  /// No description provided for @whatsappMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Type your message to send on WhatsApp...'**
  String get whatsappMessageHint;

  /// No description provided for @sendWhatsappBtn.
  ///
  /// In en, this message translates to:
  /// **'Send via WhatsApp'**
  String get sendWhatsappBtn;

  /// No description provided for @designerLabel.
  ///
  /// In en, this message translates to:
  /// **'Designed & Developed by'**
  String get designerLabel;

  /// No description provided for @designerName.
  ///
  /// In en, this message translates to:
  /// **'Ibrahim Osama Ibrahim'**
  String get designerName;

  /// No description provided for @vowelsLikeHarakatTitle.
  ///
  /// In en, this message translates to:
  /// **'Why English Vowels Work Like Arabic Harakat'**
  String get vowelsLikeHarakatTitle;

  /// No description provided for @vowelsLikeHarakatDesc.
  ///
  /// In en, this message translates to:
  /// **'Just like Fatha, Kasra, and Damma in Arabic, the vowels (a e i o u) give sound and shape to consonants:'**
  String get vowelsLikeHarakatDesc;

  /// No description provided for @harakatTapToHear.
  ///
  /// In en, this message translates to:
  /// **'Tap any vowel or syllable to listen'**
  String get harakatTapToHear;

  /// No description provided for @letterSoundsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Letter Sounds (Not Names)'**
  String get letterSoundsSectionTitle;

  /// No description provided for @letterSoundsSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'26 reading sounds · Sound vs Name'**
  String get letterSoundsSectionSubtitle;

  /// No description provided for @letterSoundsRuleBanner.
  ///
  /// In en, this message translates to:
  /// **'When reading words, we use the letter\'s SOUND, not its name! For example, C sounds like /k/ (Cat), not \'See\', and W sounds like /w/ (Water), not \'Double-U\'.'**
  String get letterSoundsRuleBanner;

  /// No description provided for @notLetterNamePrefix.
  ///
  /// In en, this message translates to:
  /// **'Not its name'**
  String get notLetterNamePrefix;

  /// No description provided for @soundFocusLabel.
  ///
  /// In en, this message translates to:
  /// **'Reading Sound'**
  String get soundFocusLabel;

  /// No description provided for @quickSoundGridTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap any letter to hear its SOUND'**
  String get quickSoundGridTitle;

  /// No description provided for @soundTestPrompt.
  ///
  /// In en, this message translates to:
  /// **'Listen to the sound and pick the matching letter:'**
  String get soundTestPrompt;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorNetwork;

  /// No description provided for @errorAudioPlayback.
  ///
  /// In en, this message translates to:
  /// **'Unable to play audio on this device'**
  String get errorAudioPlayback;

  /// No description provided for @errorStorage.
  ///
  /// In en, this message translates to:
  /// **'Local storage error occurred'**
  String get errorStorage;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
