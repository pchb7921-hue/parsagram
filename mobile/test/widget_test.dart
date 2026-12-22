import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parsagram/features/auth/auth_controller.dart';
import 'package:parsagram/main.dart';

class SignedOut extends AuthController {
  @override
  Future<User?> build() async => null;
}

void main() {
  testWidgets('signed out user sees Persian login', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [authProvider.overrideWith(SignedOut.new)],
      child: const ParsagramApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('ورود'), findsWidgets);
  });
}
