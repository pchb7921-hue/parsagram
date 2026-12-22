import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/form.dart';
import '../../core/l10n.dart';
import '../auth/auth_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final form = GlobalKey<FormState>();
  late final user = ref.read(authProvider).value;
  late final name = TextEditingController(text: user?['display_name']);
  late final username = TextEditingController(text: user?['username']);
  bool busy = false;

  @override
  void dispose() {
    name.dispose();
    username.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() action, [String? done]) async {
    setState(() => busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.read(authProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(context.t('پروفایل', 'Profile')), actions: const [LanguageButton()]),
      body: Form(
        key: form,
        child: ListView(padding: const EdgeInsets.all(24), children: [
          Text(user?['email'] ?? '', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          field(context, name, context.t('نام نمایشی', 'Display name'), r'\S', ltr: false),
          field(context, username, context.t('نام کاربری', 'Username'), r'^[a-zA-Z]\w{3,31}$'),
          FilledButton(
            onPressed: busy
                ? null
                : () {
                    if (!form.currentState!.validate()) return;
                    run(() => auth.saveProfile({'display_name': name.text.trim(), 'username': username.text.trim()}),
                        context.t('ذخیره شد', 'Saved'));
                  },
            child: Text(context.t('ذخیره', 'Save')),
          ),
          TextButton(onPressed: busy ? null : () => run(auth.logout), child: Text(context.t('خروج از حساب', 'Log out'))),
        ]),
      ),
    );
  }
}
