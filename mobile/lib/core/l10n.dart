import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localeProvider = StateProvider<Locale>((ref) => const Locale('fa'));

extension Tr on BuildContext {
  String t(String fa, String en) => Localizations.localeOf(this).languageCode == 'fa' ? fa : en;
}

class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton(
        onPressed: () => ref.read(localeProvider.notifier).state = Locale(context.t('en', 'fa')),
        child: Text(context.t('English', 'فارسی')),
      );
}
