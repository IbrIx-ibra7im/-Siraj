import 'package:hive_flutter/hive_flutter.dart';
import 'package:my_app/core/config/supabase_config.dart';
import 'package:my_app/data/models/user_profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  ProfileRepository({
    required Box<dynamic> settingsBox,
    required Box<dynamic> accountsBox,
    required Box<dynamic> syncQueueBox,
    SupabaseClient? supabaseClient,
  })  : _settingsBox = settingsBox,
        _accountsBox = accountsBox,
        _syncQueueBox = syncQueueBox,
        _supabase = supabaseClient;

  final Box<dynamic> _settingsBox;
  final Box<dynamic> _accountsBox;
  final Box<dynamic> _syncQueueBox;
  final SupabaseClient? _supabase;

  static const _profileKey = 'current_profile';

  UserProfile getCurrentProfile() {
    final raw = _settingsBox.get(_profileKey);
    if (raw is Map) {
      return UserProfile.fromMap(raw);
    }
    final savedLocale = (_settingsBox.get('locale') as String?) ?? 'ar';
    return UserProfile(
      id: 'guest',
      displayName: 'Guest',
      isGuest: true,
      uiLocale: savedLocale,
      explanationLang: (_settingsBox.get('explanation_lang') as String?) ?? savedLocale,
      audioLang: (_settingsBox.get('audio_lang') as String?) ?? 'en',
      accent: (_settingsBox.get('accent') as String?) ?? 'us',
      syncedWithCloud: false,
    );
  }

  Future<void> saveProfileLocally(UserProfile profile) async {
    await _settingsBox.put(_profileKey, profile.toMap());
    await _settingsBox.put('locale', profile.uiLocale);
    await _settingsBox.put('explanation_lang', profile.explanationLang);
    await _settingsBox.put('audio_lang', profile.audioLang);
    await _settingsBox.put('accent', profile.accent);
    if (!profile.isGuest && profile.email != null) {
      await _accountsBox.put(profile.email!.toLowerCase(), profile.toMap());
    }
  }

  Future<bool> updateLocale(String code, {bool isOnline = true}) async {
    final current = getCurrentProfile().copyWith(uiLocale: code);
    return _updateProfileAndSync(current, isOnline: isOnline);
  }

  Future<bool> updateAudioSettings({
    String? explanationLang,
    String? audioLang,
    String? accent,
    bool isOnline = true,
  }) async {
    final current = getCurrentProfile().copyWith(
      explanationLang: explanationLang,
      audioLang: audioLang,
      accent: accent,
    );
    return _updateProfileAndSync(current, isOnline: isOnline);
  }

  Future<bool> _updateProfileAndSync(
    UserProfile profile, {
    required bool isOnline,
  }) async {
    await saveProfileLocally(profile.copyWith(syncedWithCloud: false));

    if (!profile.isGuest && isOnline && _supabase != null && SupabaseConfig.isConfigured) {
      try {
        await _supabase.from('profiles').upsert({
          'id': profile.id,
          'email': profile.email,
          'display_name': profile.displayName,
          'ui_locale': profile.uiLocale,
          'explanation_lang': profile.explanationLang,
          'audio_lang': profile.audioLang,
          'accent': profile.accent,
        });
        await saveProfileLocally(profile.copyWith(syncedWithCloud: true));
        return true;
      } catch (_) {
        await _queueSync(profile);
        return false;
      }
    }

    if (!profile.isGuest) {
      await _queueSync(profile);
    }
    return false;
  }

  Future<void> _queueSync(UserProfile profile) async {
    await _syncQueueBox.put('profile_${profile.id}', profile.toMap());
  }

  int get pendingSyncCount => _syncQueueBox.length;

  Future<bool> flushSyncQueue({required bool isOnline}) async {
    if (!isOnline || _syncQueueBox.isEmpty) return false;
    if (_supabase == null || !SupabaseConfig.isConfigured) {
      // Mark local account profile synced in local-only mode.
      final current = getCurrentProfile();
      if (!current.isGuest) {
        await saveProfileLocally(current.copyWith(syncedWithCloud: true));
      }
      await _syncQueueBox.clear();
      return true;
    }

    try {
      for (final key in _syncQueueBox.keys.toList()) {
        final raw = _syncQueueBox.get(key);
        if (raw is Map) {
          final p = UserProfile.fromMap(raw);
          await _supabase.from('profiles').upsert({
            'id': p.id,
            'email': p.email,
            'display_name': p.displayName,
            'ui_locale': p.uiLocale,
            'explanation_lang': p.explanationLang,
            'audio_lang': p.audioLang,
            'accent': p.accent,
          });
        }
        await _syncQueueBox.delete(key);
      }
      final current = getCurrentProfile();
      await saveProfileLocally(current.copyWith(syncedWithCloud: true));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Signs in with Supabase when configured & online, or falls back to local Hive accounts
  /// so students can test multi-device/account locale restoration even without network.
  Future<UserProfile> signIn({
    required String email,
    required String password,
    required bool isOnline,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (isOnline && _supabase != null && SupabaseConfig.isConfigured) {
      final response = await _supabase.auth.signInWithPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = response.user;
      if (user != null) {
        final row = await _supabase
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle();
        final profile = UserProfile(
          id: user.id,
          email: normalizedEmail,
          displayName: (row?['display_name'] as String?) ??
              normalizedEmail.split('@').first,
          isGuest: false,
          uiLocale: (row?['ui_locale'] as String?) ?? 'ar',
          explanationLang: (row?['explanation_lang'] as String?) ?? 'ar',
          audioLang: (row?['audio_lang'] as String?) ?? 'en',
          accent: (row?['accent'] as String?) ?? 'us',
          syncedWithCloud: true,
        );
        await saveProfileLocally(profile);
        return profile;
      }
    }

    // Local Hive account lookup for offline sign-in
    final existing = _accountsBox.get(normalizedEmail);
    if (existing is Map) {
      final savedPassword = _accountsBox.get('pw_$normalizedEmail') as String?;
      if (savedPassword != null && savedPassword != password) {
        throw const FormatException('invalid_credentials');
      }
      final profile = UserProfile.fromMap(existing);
      await saveProfileLocally(profile);
      return profile;
    }

    throw const FormatException('invalid_credentials');
  }

  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String displayName,
    required String currentLocale,
    required bool isOnline,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = displayName.trim().isEmpty
        ? normalizedEmail.split('@').first
        : displayName.trim();

    if (isOnline && _supabase != null && SupabaseConfig.isConfigured) {
      final response = await _supabase.auth.signUp(
        email: normalizedEmail,
        password: password,
      );
      final user = response.user;
      if (user != null) {
        final profile = UserProfile(
          id: user.id,
          email: normalizedEmail,
          displayName: trimmedName,
          isGuest: false,
          uiLocale: currentLocale,
          explanationLang: currentLocale,
          audioLang: 'en',
          accent: 'us',
          syncedWithCloud: true,
        );
        await _supabase.from('profiles').upsert({
          'id': profile.id,
          'email': profile.email,
          'display_name': profile.displayName,
          'ui_locale': profile.uiLocale,
          'explanation_lang': profile.explanationLang,
          'audio_lang': profile.audioLang,
          'accent': profile.accent,
        });
        await saveProfileLocally(profile);
        return profile;
      }
    }

    final profile = UserProfile(
      id: 'local_${normalizedEmail.hashCode.abs()}',
      email: normalizedEmail,
      displayName: trimmedName,
      isGuest: false,
      uiLocale: currentLocale,
      explanationLang: currentLocale,
      audioLang: 'en',
      accent: 'us',
      syncedWithCloud: false,
    );
    await _accountsBox.put('pw_$normalizedEmail', password);
    await saveProfileLocally(profile);
    await _queueSync(profile);
    return profile;
  }

  Future<UserProfile> continueAsGuest(String currentLocale) async {
    final guest = UserProfile(
      id: 'guest',
      displayName: 'Guest',
      isGuest: true,
      uiLocale: currentLocale,
      explanationLang: (_settingsBox.get('explanation_lang') as String?) ?? currentLocale,
      audioLang: (_settingsBox.get('audio_lang') as String?) ?? 'en',
      accent: (_settingsBox.get('accent') as String?) ?? 'us',
      syncedWithCloud: false,
    );
    await saveProfileLocally(guest);
    return guest;
  }

  Future<void> signOut() async {
    if (_supabase != null && SupabaseConfig.isConfigured) {
      try {
        await _supabase.auth.signOut();
      } catch (_) {}
    }
    final locale = (_settingsBox.get('locale') as String?) ?? 'ar';
    await continueAsGuest(locale);
  }
}
