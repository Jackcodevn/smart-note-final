import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/errors.dart';
import '../../../core/utils/validators.dart';
import '../../../state/profile_controller.dart';
import '../../widgets/state_views.dart';
import '../../widgets/user_avatar.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _busy = false;
  bool _filled = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: AttachmentRules.avatarExtensions,
        withData: true,
      );
      final file = result?.files.single;
      if (file == null || file.bytes == null) return; // cancelled
      final error = AttachmentRules.validateAvatar(file.name, file.size);
      if (error != null) {
        if (mounted) showMessage(context, error, error: true);
        return;
      }
      setState(() => _busy = true);
      await ref.read(profileControllerProvider.notifier).uploadAvatar(file.name, file.bytes!);
      if (mounted) showMessage(context, 'Avatar updated');
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveName() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(profileControllerProvider.notifier).updateDisplayName(_name.text);
      if (mounted) showMessage(context, 'Profile saved');
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(profileControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: friendlyError(e),
          onRetry: () => ref.read(profileControllerProvider.notifier).reload(),
        ),
        data: (profile) {
          if (profile == null) {
            return const EmptyView(icon: Icons.cloud_off, title: 'Profile unavailable offline');
          }
          if (!_filled) {
            _name.text = profile.displayName;
            _filled = true;
          }
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Stack(children: [
                          UserAvatar(profile: profile, radius: 56),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: IconButton.filled(
                              tooltip: 'Change avatar',
                              onPressed: _busy ? null : _pickAvatar,
                              icon: const Icon(Icons.photo_camera_outlined),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 8),
                      const Text('JPG, PNG or WebP, up to 2 MB', textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'Display name', prefixIcon: Icon(Icons.person_outline)),
                        validator: Validators.displayName,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: profile.email,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.email_outlined),
                          suffixIcon: Tooltip(
                            message: profile.emailVerified ? 'Verified' : 'Not verified',
                            child: Icon(profile.emailVerified ? Icons.verified : Icons.error_outline,
                                color: profile.emailVerified ? Colors.green : Theme.of(context).colorScheme.error),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton(onPressed: _busy ? null : _saveName, child: const Text('Save changes')),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/change-password'),
                        icon: const Icon(Icons.password),
                        label: const Text('Change password'),
                      ),
                      if (!profile.emailVerified)
                        TextButton(onPressed: () => context.push('/verify-email'), child: const Text('Verify email')),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
