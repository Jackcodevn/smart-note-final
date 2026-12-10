import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/errors.dart';
import '../core/utils/validators.dart';
import '../data/models/user_profile.dart';
import 'providers.dart';

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, UserProfile?>(ProfileController.new);

class ProfileController extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    final uid = ref.watch(currentUserIdProvider);
    if (uid == null) return null;
    final cache = await ref.watch(userCacheProvider.future);
    final cachedRaw = cache?.meta('profile');
    final cached = cachedRaw == null
        ? null
        : UserProfile.fromRow(jsonDecode(cachedRaw) as Map<String, dynamic>);
    try {
      var profile = await ref.read(profileRemoteProvider).fetch(uid);
      if (!profile.emailVerified) {
        try {
          if (await ref.read(authApiProvider).markVerifiedIfPossible()) {
            profile = profile.copyWith(emailVerified: true);
          }
        } catch (_) {}
      }
      await cache?.putMeta('profile', jsonEncode(profile.toJson()));
      return profile;
    } catch (e) {
      if (cached != null) return cached; // offline: last known profile
      if (isNetworkError(e)) return null;
      rethrow;
    }
  }

  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> _store(UserProfile p) async {
    state = AsyncData(p);
    final cache = ref.read(userCacheProvider).valueOrNull;
    await cache?.putMeta('profile', jsonEncode(p.toJson()));
  }

  Future<void> updateDisplayName(String name) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final error = Validators.displayName(name);
    if (error != null) throw AppException(error);
    await ref.read(profileRemoteProvider).updateDisplayName(current.id, name);
    await _store(current.copyWith(displayName: name.trim()));
  }

  Future<void> uploadAvatar(String fileName, Uint8List bytes) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final error = AttachmentRules.validateAvatar(fileName, bytes.length);
    if (error != null) throw AppException(error);
    final url = await ref.read(profileRemoteProvider).uploadAvatar(current.id, fileName, bytes);
    await _store(current.copyWith(avatarUrl: url));
  }

  Future<bool> verifyEmailCode(String code) async {
    final ok = await ref.read(authApiProvider).verifyEmailCode(code);
    final current = state.valueOrNull;
    if (ok && current != null) await _store(current.copyWith(emailVerified: true));
    return ok;
  }
}
