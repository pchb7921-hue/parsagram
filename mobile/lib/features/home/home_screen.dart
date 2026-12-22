import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../auth/auth_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = (ref.watch(authProvider).value?['display_name'] ?? '') as String;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('پارساگرام', 'Parsagram')), actions: [
        IconButton(
          tooltip: context.t('پروفایل', 'Profile'),
          onPressed: () => context.push('/profile'),
          icon: CircleAvatar(child: Text(name.characters.take(1).toString())),
        ),
      ]),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.forum_outlined, size: 72, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(context.t('هنوز گفتگویی ندارید', 'No conversations yet')),
          Text(context.t('پیام‌رسانی در فاز بعد اضافه می‌شود', 'Messaging arrives in the next phase')),
        ]),
      ),
    );
  }
}
