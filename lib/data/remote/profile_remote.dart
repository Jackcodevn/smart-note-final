import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/utils/validators.dart';
import '../models/user_profile.dart';

abstract class ProfileRemote {
  Future<UserProfile> fetch(String userId);
  Future<void> updateDisplayName(String userId, String name);
  Future<String> uploadAvatar(String userId, String fileName, Uint8List bytes);
  Future<void> savePreferences(String userId, Map<String, dynamic> prefs);
}

class SupabaseProfileRemote implements ProfileRemote {
  SupabaseProfileRemote(this._client);
  final SupabaseClient _client;

  @override
  Future<UserProfile> fetch(String userId) async {
    final row = await _client.from('profiles').select().eq('id', userId).single();
    return UserProfile.fromRow(row);
  }

  @override
  Future<void> updateDisplayName(String userId, String name) => _client
      .from('profiles')
      .update({'display_name': name.trim(), 'updated_at': DateTime.now().toUtc().toIso8601String()})
      .eq('id', userId);

  @override
  Future<String> uploadAvatar(String userId, String fileName, Uint8List bytes) async {
    final ext = AttachmentRules.extensionOf(fileName);
    final path = '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _client.storage.from('avatars').uploadBinary(path, bytes,
        fileOptions: FileOptions(contentType: AttachmentRules.mimeTypeOf(fileName)));
    final url = _client.storage.from('avatars').getPublicUrl(path);
    await _client.from('profiles').update({
      'avatar_url': url,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', userId);
    return url;
  }

  @override
  Future<void> savePreferences(String userId, Map<String, dynamic> prefs) =>
      _client.from('profiles').update({'preferences': prefs}).eq('id', userId);
}
