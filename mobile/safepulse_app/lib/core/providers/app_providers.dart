import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/care/data/care_repository.dart';
import '../config/app_config.dart';
import '../models/auth_and_core_dtos.dart';
import '../network/api_client.dart';
import '../storage/token_store.dart';

final tokenStoreProvider = Provider<TokenStore>((ref) => SecureTokenStore());

final preferencesStoreProvider = Provider<PreferencesStore>(
  (ref) => PreferencesStore(),
);

final sessionExpiredControllerProvider = Provider<StreamController<void>>((
  ref,
) {
  final controller = StreamController<void>.broadcast();
  ref.onDispose(controller.close);
  return controller;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenStore = ref.watch(tokenStoreProvider);
  final expiredStream = ref.watch(sessionExpiredControllerProvider);
  return ApiClient(
    baseUrl: AppConfig.apiBaseUrl,
    tokenStore: tokenStore,
    onSessionExpired: () => expiredStream.add(null),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    apiClient: ref.watch(apiClientProvider),
    tokenStore: ref.watch(tokenStoreProvider),
  );
});

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    _loadInitial();
    return const Locale('ar');
  }

  Future<void> _loadInitial() async {
    final code = await ref
        .read(preferencesStoreProvider)
        .getPreferredLanguage();
    state = Locale(code);
  }

  Future<void> setLanguage(
    String languageCode, {
    bool syncRemote = false,
  }) async {
    final normalized = languageCode == 'en' ? 'en' : 'ar';
    state = Locale(normalized);
    await ref.read(preferencesStoreProvider).setPreferredLanguage(normalized);

    if (syncRemote) {
      final token = await ref.read(tokenStoreProvider).getAccessToken();
      if (token != null && token.isNotEmpty) {
        try {
          final updatedProfile = await ref
              .read(authRepositoryProvider)
              .updateLanguage(normalized);
          ref
              .read(authStateProvider.notifier)
              .setAuthenticatedProfile(updatedProfile);
        } catch (_) {
          // Keep local preference even if offline.
        }
      }
    }
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthSessionState {
  const AuthSessionState({
    required this.status,
    this.profile,
    this.hasChosenLanguage = false,
  });

  final AuthStatus status;
  final ProfileDto? profile;
  final bool hasChosenLanguage;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get onboardingCompleted => profile?.onboardingCompleted ?? false;

  AuthSessionState copyWith({
    AuthStatus? status,
    ProfileDto? profile,
    bool clearProfile = false,
    bool? hasChosenLanguage,
  }) {
    return AuthSessionState(
      status: status ?? this.status,
      profile: clearProfile ? null : (profile ?? this.profile),
      hasChosenLanguage: hasChosenLanguage ?? this.hasChosenLanguage,
    );
  }
}

class AuthNotifier extends Notifier<AuthSessionState> {
  StreamSubscription<void>? _expiredSub;

  @override
  AuthSessionState build() {
    _expiredSub?.cancel();
    _expiredSub = ref.read(sessionExpiredControllerProvider).stream.listen((_) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        clearProfile: true,
      );
    });
    ref.onDispose(() => _expiredSub?.cancel());
    return const AuthSessionState(status: AuthStatus.unknown);
  }

  Future<void> initializeSession() async {
    final prefs = ref.read(preferencesStoreProvider);
    final hasLang = await prefs.hasChosenLanguage();
    final tokenStore = ref.read(tokenStoreProvider);
    final accessToken = await tokenStore.getAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      state = AuthSessionState(
        status: AuthStatus.unauthenticated,
        hasChosenLanguage: hasLang,
      );
      return;
    }

    try {
      final profile = await ref.read(authRepositoryProvider).getProfile();
      await ref
          .read(localeProvider.notifier)
          .setLanguage(profile.preferredLanguage);
      state = AuthSessionState(
        status: AuthStatus.authenticated,
        profile: profile,
        hasChosenLanguage: true,
      );
    } catch (_) {
      await tokenStore.clearTokens();
      state = AuthSessionState(
        status: AuthStatus.unauthenticated,
        hasChosenLanguage: hasLang,
      );
    }
  }

  Future<void> login(String email, String password) async {
    await ref
        .read(authRepositoryProvider)
        .login(email: email, password: password);
    final profile = await ref.read(authRepositoryProvider).getProfile();
    await ref
        .read(localeProvider.notifier)
        .setLanguage(profile.preferredLanguage);
    state = state.copyWith(
      status: AuthStatus.authenticated,
      profile: profile,
      hasChosenLanguage: true,
    );
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required int age,
    required String preferredLanguage,
    required List<String> chronicConditionCodes,
  }) async {
    await ref
        .read(authRepositoryProvider)
        .register(
          fullName: fullName,
          email: email,
          password: password,
          age: age,
          preferredLanguage: preferredLanguage,
          chronicConditionCodes: chronicConditionCodes,
        );
    final profile = await ref.read(authRepositoryProvider).getProfile();
    state = state.copyWith(
      status: AuthStatus.authenticated,
      profile: profile,
      hasChosenLanguage: true,
    );
  }

  Future<void> completeOnboarding() async {
    await ref.read(authRepositoryProvider).completeOnboarding();
    final profile = await ref.read(authRepositoryProvider).getProfile();
    state = state.copyWith(status: AuthStatus.authenticated, profile: profile);
  }

  void setAuthenticatedProfile(ProfileDto profile) {
    state = state.copyWith(status: AuthStatus.authenticated, profile: profile);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      clearProfile: true,
    );
  }
}

final authStateProvider = NotifierProvider<AuthNotifier, AuthSessionState>(
  AuthNotifier.new,
);

final chronicConditionsCatalogProvider =
    FutureProvider<List<ChronicConditionDto>>((ref) async {
      return ref.read(authRepositoryProvider).getChronicConditionCatalog();
    });

final careRepositoryProvider = Provider<CareRepository>(
  (ref) => CareRepository(ref.watch(apiClientProvider)),
);
