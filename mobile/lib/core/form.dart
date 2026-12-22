import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'l10n.dart';

Widget field(BuildContext context, TextEditingController c, String label, String pattern,
        {bool secret = false, bool ltr = true}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        obscureText: secret,
        textDirection: ltr ? TextDirection.ltr : null,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        validator: (v) => RegExp(pattern).hasMatch(v ?? '') ? null : context.t('مقدار نامعتبر', 'Invalid value'),
      ),
    );

String errorText(BuildContext context, Object error) {
  final code = error is DioException ? error.response?.statusCode : null;
  return switch (code) {
    401 => context.t('ایمیل یا رمز نادرست است', 'Wrong email or password'),
    409 => context.t('ایمیل یا نام کاربری قبلاً ثبت شده', 'Email or username is taken'),
    422 => context.t('اطلاعات نامعتبر است', 'Invalid input'),
    429 => context.t('کمی صبر کنید', 'Too many attempts, wait a minute'),
    _ => context.t('ارتباط با سرور ناموفق بود', 'Cannot reach the server'),
  };
}
