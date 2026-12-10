import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/local/key_value_store.dart';
import '../data/local/note_cache.dart';
import '../data/remote/ai_remote.dart';
import '../data/remote/attachments_remote.dart';
import '../data/remote/auth_api.dart';
import '../data/remote/lock_remote.dart';
import '../data/remote/notes_remote.dart';
import '../data/remote/profile_remote.dart';
import '../data/remote/realtime_remote.dart';
import '../data/remote/sharing_remote.dart';
import '../data/sync/connectivity_service.dart';

// ---------------------------------------------------------------------------
// Dependency injection. Every data source is behind an interface so tests can
// override it (see test/fakes/fakes.dart).
// ---------------------------------------------------------------------------
final supabaseClientProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

final authApiProvider =
    Provider<AuthApi>((ref) => SupabaseAuthApi(ref.watch(supabaseClientProvider)));
final notesRemoteProvider =
    Provider<NotesRemote>((ref) => SupabaseNotesRemote(ref.watch(supabaseClientProvider)));
final lockRemoteProvider =
    Provider<LockRemote>((ref) => SupabaseLockRemote(ref.watch(supabaseClientProvider)));
final sharingRemoteProvider =
    Provider<SharingRemote>((ref) => SupabaseSharingRemote(ref.watch(supabaseClientProvider)));
final attachmentsRemoteProvider = Provider<AttachmentsRemote>(
    (ref) => SupabaseAttachmentsRemote(ref.watch(supabaseClientProvider)));
final aiRemoteProvider =
    Provider<AiRemote>((ref) => SupabaseAiRemote(ref.watch(supabaseClientProvider)));
final profileRemoteProvider =
    Provider<ProfileRemote>((ref) => SupabaseProfileRemote(ref.watch(supabaseClientProvider)));
final realtimeRemoteProvider =
    Provider<RealtimeRemote>((ref) => SupabaseRealtimeRemote(ref.watch(supabaseClientProvider)));
final connectivityProvider =
    Provider<ConnectivityService>((ref) => PlatformConnectivityService());
final storeFactoryProvider = Provider<StoreFactory>((ref) => HiveKeyValueStore.open);

// ---------------------------------------------------------------------------
// Session
// ---------------------------------------------------------------------------
class AuthNotifier extends ChangeNotifier {
  AuthNotifier(AuthApi api) {
    _userId = api.currentUserId;
    _sub = api.userIdChanges.listen((id) {
      if (id != _userId) {
        _userId = id;
        notifyListeners();
      }
    });
  }

  String? _userId;
  late final StreamSubscription<String?> _sub;

  String? get userId => _userId;
  bool get isLoggedIn => _userId != null;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final authNotifierProvider =
    ChangeNotifierProvider<AuthNotifier>((ref) => AuthNotifier(ref.watch(authApiProvider)));

final currentUserIdProvider = Provider<String?>((ref) => ref.watch(authNotifierProvider).userId);

/// Opens the signed-in user's own local database; closed on sign-out.
final userCacheProvider = FutureProvider<NoteCache?>((ref) async {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return null;
  final store = await ref.watch(storeFactoryProvider)(NoteCache.storeNameFor(uid));
  ref.onDispose(store.close);
  return NoteCache(store);
});

/// Passwords of notes the user unlocked in this session (memory only, never
/// persisted, cleared on sign-out). Used to edit protected notes and to let
/// AI features read them only after an explicit unlock.
final unlockedNotesProvider = StateProvider<Map<String, String>>((ref) {
  ref.watch(currentUserIdProvider);
  return const {};
});

/// UI filter state for the home screen.
final searchQueryProvider = StateProvider<String>((ref) => '');
final labelFilterProvider = StateProvider<Set<String>>((ref) => const {});

/// Latest realtime notification text (e.g. "Alice shared ... with you").
final incomingNotificationProvider = StateProvider<String?>((ref) => null);
