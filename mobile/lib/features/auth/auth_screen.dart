import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/form.dart';
import '../../core/l10n.dart';
import 'auth_controller.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, required this.register});
  final bool register;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final username = TextEditingController();
  final name = TextEditingController();
  final password = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    for (final c in [email, username, name, password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    final r = widget.register;
    try {
      await ref.read(authProvider.notifier).signIn(r ? '/auth/register' : '/auth/login', {
        'email': email.text.trim(),
        'password': password.text,
        if (r) 'username': username.text.trim(),
        if (r) 'display_name': name.text.trim(),
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.register;
    final title = r ? context.t('ساخت حساب', 'Create account') : context.t('ورود', 'Log in');
    return Scaffold(
      appBar: AppBar(actions: const [LanguageButton()]),
      body: Form(
        key: form,
        child: ListView(padding: const EdgeInsets.all(24), children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          field(context, email, context.t('ایمیل', 'Email'), r'^\s*\S+@\S+\.\S+\s*$'),
          if (r) field(context, username, context.t('نام کاربری (انگلیسی)', 'Username'), r'^[a-zA-Z]\w{3,31}$'),
          if (r) field(context, name, context.t('نام نمایشی', 'Display name'), r'\S', ltr: false),
          field(context, password, context.t('رمز عبور', 'Password'), r ? r'^.{8,128}$' : r'.', secret: true),
          FilledButton(onPressed: busy ? null : submit, child: busy ? const LinearProgressIndicator() : Text(title)),
          TextButton(
            onPressed: busy ? null : () => context.go(r ? '/login' : '/register'),
            child: Text(r ? context.t('حساب دارم', 'I have an account') : context.t('ساخت حساب جدید', 'Create an account')),
          ),
        ]),
      ),
    );
  }
}
