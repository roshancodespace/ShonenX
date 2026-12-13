import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shonenx/shared/providers/storage_provider.dart';

class OnboardingNotifier extends Notifier<bool> {
  static const _key = 'onboarding_complete';

  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_key) ?? false;
  }

  Future<void> completeOnboarding() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_key, true);
    if (ref.mounted) state = true;
  }

  Future<void> resetOnboarding() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_key, false);
    if (ref.mounted) state = false;
  }
}

final onboardingProvider =
    NotifierProvider.autoDispose<OnboardingNotifier, bool>(() {
      return OnboardingNotifier();
    });

class PrivacyPolicyNotifier extends Notifier<bool> {
  static const _key = 'privacy_policy_accepted';
  static const _acceptedDateKey = 'privacy_policy_last_updated';
  static const _cachedDateKey = 'privacy_policy_remote_last_updated';
  static const _cachedMdKey = 'privacy_policy_cached_md';
  static const _rawUrl =
      'https://raw.githubusercontent.com/roshancodespace/ShonenX/main/docs/privacy-policy.md';

  static final _lastUpdatedRegex = RegExp(
    r'\*\*Last Updated:\*\*\s*(.+)',
    caseSensitive: false,
  );

  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final accepted = prefs.getBool(_key) ?? false;
    if (!accepted) return false;
    final acceptedDate = prefs.getString(_acceptedDateKey);
    final cachedRemoteDate = prefs.getString(_cachedDateKey);
    if (cachedRemoteDate != null &&
        acceptedDate != null &&
        cachedRemoteDate != acceptedDate) {
      return false;
    }
    return true;
  }

  String? get cachedMarkdown =>
      ref.read(sharedPreferencesProvider).getString(_cachedMdKey);

  String? get latestLastUpdated =>
      ref.read(sharedPreferencesProvider).getString(_cachedDateKey);

  static String? extractLastUpdated(String markdown) {
    final match = _lastUpdatedRegex.firstMatch(markdown);
    return match?.group(1)?.trim();
  }

  Future<String?> fetchAndCheckUpdates({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final prefs = ref.read(sharedPreferencesProvider);
    try {
      final response = await http.get(Uri.parse(_rawUrl)).timeout(timeout);
      if (response.statusCode == 200 && response.body.trim().isNotEmpty) {
        final md = response.body;
        await prefs.setString(_cachedMdKey, md);
        final remoteDate = extractLastUpdated(md);
        if (remoteDate != null && remoteDate.isNotEmpty) {
          await prefs.setString(_cachedDateKey, remoteDate);
          final acceptedDate = prefs.getString(_acceptedDateKey);
          if ((prefs.getBool(_key) ?? false) && acceptedDate != remoteDate) {
            await prefs.setBool(_key, false);
            if (ref.mounted) state = false;
          }
        }
        return md;
      }
    } catch (_) {}
    return prefs.getString(_cachedMdKey);
  }

  Future<void> accept({String? lastUpdated}) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final dateToSave = lastUpdated ?? prefs.getString(_cachedDateKey);
    if (dateToSave != null && dateToSave.isNotEmpty) {
      await prefs.setString(_acceptedDateKey, dateToSave);
    }
    await prefs.setBool(_key, true);
    if (ref.mounted) state = true;
  }

  Future<void> reset() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_key, false);
    await prefs.remove(_acceptedDateKey);
    if (ref.mounted) state = false;
  }
}

final privacyPolicyAcceptedProvider =
    NotifierProvider.autoDispose<PrivacyPolicyNotifier, bool>(() {
      return PrivacyPolicyNotifier();
    });
