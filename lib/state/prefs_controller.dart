import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/user_preferences.dart';
import 'profile_controller.dart';
import 'providers.dart';

final prefsControllerProvider =
    NotifierProvider<PrefsController, UserPreferences>(PrefsController.new);

/// Preferences are stored locally (instant, offline) and in the user's
/// profile row (follows the user to other devices/platforms). The newest
/// `updatedAt` wins.
class PrefsController extends Notifier<UserPreferences> {
  @override
  UserPreferences build() {
    final cache = ref.watch(userCacheProvider).valueOrNull;
    final raw = cache?.meta('prefs');
    var prefs = raw == null
        ? const UserPreferences()
        : UserPreferences.fromJson(jsonDecode(raw) as Map<String, dynamic>);

    final remoteMap = ref.watch(profileControllerProvider.select((p) => p.valueOrNull?.preferences));
    if (remoteMap != null && remoteMap.isNotEmpty) {
      final remote = UserPreferences.fromJson(remoteMap);
      final remoteTime = remote.updatedAt;
      final localTime = prefs.updatedAt;
      if (remoteTime != null && (localTime == null || remoteTime.isAfter(localTime))) {
        prefs = remote;
        cache?.putMeta('prefs', jsonEncode(prefs.toJson()));
      }
    }
    if (cache?.meta('prefs_dirty') == '1') {
      Future.microtask(() => _pushRemote(prefs));
    }
    return prefs;
  }

  Future<void> update(UserPreferences Function(UserPreferences) change) async {
    final next = change(state).copyWith(updatedAt: DateTime.now().toUtc());
    state = next;
    final cache = ref.read(userCacheProvider).valueOrNull;
    await cache?.putMeta('prefs', jsonEncode(next.toJson()));
    await _pushRemote(next);
  }

  Future<void> _pushRemote(UserPreferences prefs) async {
    final cache = ref.read(userCacheProvider).valueOrNull;
    final uid = ref.read(currentUserIdProvider);
    if (uid == null) return;
    try {
      await ref.read(profileRemoteProvider).savePreferences(uid, prefs.toJson());
      await cache?.removeMeta('prefs_dirty');
    } catch (_) {
      await cache?.putMeta('prefs_dirty', '1'); // retried on next start
    }
  }
}
