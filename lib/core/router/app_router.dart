import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../state/providers.dart';
import '../../ui/screens/ai/ask_ai_screen.dart';
import '../../ui/screens/auth/forgot_password_screen.dart';
import '../../ui/screens/auth/login_screen.dart';
import '../../ui/screens/auth/register_screen.dart';
import '../../ui/screens/auth/reset_password_screen.dart';
import '../../ui/screens/auth/verify_email_screen.dart';
import '../../ui/screens/editor/note_editor_screen.dart';
import '../../ui/screens/home/home_screen.dart';
import '../../ui/screens/labels/labels_screen.dart';
import '../../ui/screens/profile/change_password_screen.dart';
import '../../ui/screens/profile/profile_screen.dart';
import '../../ui/screens/settings/settings_screen.dart';
import '../../ui/screens/shared/shared_with_me_screen.dart';
import '../../ui/widgets/app_shell.dart';

const publicRoutes = {'/login', '/register', '/forgot-password', '/reset-password'};

/// Pure redirect rule (unit-testable): unauthenticated users go to /login,
/// signed-in users never see login/register.
String? authRedirect({required bool loggedIn, required Uri uri}) {
  final path = uri.path;
  final isPublic = publicRoutes.contains(path);
  if (!loggedIn && !isPublic) {
    final from = uri.toString();
    return from == '/' ? '/login' : '/login?from=${Uri.encodeComponent(from)}';
  }
  if (loggedIn && (path == '/login' || path == '/register' || path == '/forgot-password')) {
    final from = uri.queryParameters['from'];
    return (from != null && from.startsWith('/')) ? from : '/';
  }
  return null;
}

Page<void> _noAnimation(Widget child, GoRouterState state) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authNotifierProvider.notifier);
  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) => authRedirect(loggedIn: auth.isLoggedIn, uri: state.uri),
    routes: [
      GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
      GoRoute(path: '/register', builder: (c, s) => const RegisterScreen()),
      GoRoute(path: '/forgot-password', builder: (c, s) => const ForgotPasswordScreen()),
      GoRoute(
        path: '/reset-password',
        builder: (c, s) => ResetPasswordScreen(initialEmail: s.uri.queryParameters['email']),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', pageBuilder: (c, s) => _noAnimation(const HomeScreen(), s)),
          GoRoute(path: '/shared', pageBuilder: (c, s) => _noAnimation(const SharedWithMeScreen(), s)),
          GoRoute(path: '/ask', pageBuilder: (c, s) => _noAnimation(const AskAiScreen(), s)),
          GoRoute(path: '/labels', pageBuilder: (c, s) => _noAnimation(const LabelsScreen(), s)),
          GoRoute(path: '/settings', pageBuilder: (c, s) => _noAnimation(const SettingsScreen(), s)),
        ],
      ),
      GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen()),
      GoRoute(path: '/change-password', builder: (c, s) => const ChangePasswordScreen()),
      GoRoute(path: '/verify-email', builder: (c, s) => const VerifyEmailScreen()),
      GoRoute(
        path: '/note/:id',
        builder: (c, s) => NoteEditorScreen(key: ValueKey(s.pathParameters['id']), noteId: s.pathParameters['id']!),
      ),
    ],
  );
});
