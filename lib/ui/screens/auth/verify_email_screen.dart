import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/errors.dart';
import '../../../core/utils/validators.dart';
import '../../../state/profile_controller.dart';
import '../../../state/providers.dart';
import '../../widgets/state_views.dart';

/// Account activation: the user enters the code from the email (works on
/// every platform) or clicks the link in the same email (Web).
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  bool _busy = false;
  int _cooldown = 0;
  Timer? _timer;

  @override
  void dispose() {
    _code.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    setState(() => _cooldown = 60);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _cooldown--);
      if (_cooldown <= 0) t.cancel();
    });
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      await ref.read(authApiProvider).sendVerificationCode();
      if (mounted) showMessage(context, 'Verification email sent. Check your inbox.');
      _startCooldown();
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final ok = await ref.read(profileControllerProvider.notifier).verifyEmailCode(_code.text);
      if (!mounted) return;
      if (ok) {
        showMessage(context, 'Your account is now verified.');
        Navigator.of(context).maybePop();
      } else {
        showMessage(context, 'Verification failed. Request a new code.', error: true);
      }
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileControllerProvider).valueOrNull;
    final verified = profile?.emailVerified ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('Verify your email')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: verified
                ? const EmptyView(icon: Icons.verified, title: 'Your email is verified')
                : Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'We send a code and a link to ${profile?.email ?? 'your email'}. '
                          'Enter the code below, or open the link in this browser.',
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: _busy || _cooldown > 0 ? null : _send,
                          icon: const Icon(Icons.send),
                          label: Text(_cooldown > 0 ? 'Resend in ${_cooldown}s' : 'Send verification email'),
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _code,
                          keyboardType: TextInputType.number,
                          autofillHints: const [AutofillHints.oneTimeCode],
                          decoration: const InputDecoration(labelText: 'Verification code'),
                          validator: Validators.otp,
                          onFieldSubmitted: (_) => _verify(),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(onPressed: _busy ? null : _verify, child: const Text('Verify')),
                        TextButton(
                          onPressed: () => ref.read(profileControllerProvider.notifier).reload(),
                          child: const Text('I opened the link – refresh status'),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
