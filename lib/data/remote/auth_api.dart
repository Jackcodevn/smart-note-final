import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/env.dart';
import '../../core/utils/errors.dart';

abstract class AuthApi {
  String? get currentUserId;
  String? get currentEmail;
  Stream<String?> get userIdChanges;

  Future<void> signUp({required String email, required String password, required String displayName});
  Future<void> signIn({required String email, required String password});
  Future<void> signOut();

  /// Sends a verification code / link to the signed-in user's email.
  Future<void> sendVerificationCode();
  Future<bool> verifyEmailCode(String code);
  Future<bool> markVerifiedIfPossible();

  Future<void> sendPasswordReset(String email);
  Future<void> resetPasswordWithCode({required String email, required String code, required String newPassword});

  Future<void> changePassword({required String currentPassword, required String newPassword});
}

class SupabaseAuthApi implements AuthApi {
  SupabaseAuthApi(this._client);
  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  String? get _redirect {
    if (kIsWeb) return Uri.base.origin;
    return Env.webAppUrl.isEmpty ? null : Env.webAppUrl;
  }

  @override
  String? get currentUserId => _auth.currentUser?.id;

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Stream<String?> get userIdChanges => _auth.onAuthStateChange.map((s) => s.session?.user.id);

  @override
  Future<void> signUp({required String email, required String password, required String displayName}) async {
    final res = await _auth.signUp(
      email: email.trim(),
      password: password,
      data: {'display_name': displayName.trim()},
    );
    if (res.session == null) {
      throw AppException(
          'Account created, but Supabase "Confirm email" is enabled so you were not signed in. '
          'Disable it in Authentication > Providers > Email (see Readme.txt).');
    }
    try {
      await sendVerificationCode();
    } catch (_) {
      // The user can resend from the verification banner.
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) =>
      _auth.signInWithPassword(email: email.trim(), password: password);

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> sendVerificationCode() async {
    final email = currentEmail;
    if (email == null) throw AppException('You are not signed in.');
    await _auth.signInWithOtp(email: email, shouldCreateUser: false, emailRedirectTo: _redirect);
  }

  @override
  Future<bool> verifyEmailCode(String code) async {
    final email = currentEmail;
    if (email == null) throw AppException('You are not signed in.');
    await _auth.verifyOTP(email: email, token: code.trim(), type: OtpType.email);
    return markVerifiedIfPossible();
  }

  @override
  Future<bool> markVerifiedIfPossible() async {
    final result = await _client.rpc('mark_email_verified');
    return result == true;
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      _auth.resetPasswordForEmail(email.trim(), redirectTo: _redirect);

  @override
  Future<void> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _auth.verifyOTP(email: email.trim(), token: code.trim(), type: OtpType.recovery);
    await _auth.updateUser(UserAttributes(password: newPassword));
    // Requirement: the user must sign in manually with the new password.
    await _auth.signOut();
  }

  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    final email = currentEmail;
    if (email == null) throw AppException('You are not signed in.');
    try {
      await _auth.signInWithPassword(email: email, password: currentPassword);
    } on AuthException {
      throw AppException('Your current password is incorrect.');
    }
    if (currentPassword == newPassword) {
      throw AppException('The new password must be different from the current one.');
    }
    await _auth.updateUser(UserAttributes(password: newPassword));
    // Revoke every other session (other devices / browsers).
    await _auth.signOut(scope: SignOutScope.others);
  }
}
