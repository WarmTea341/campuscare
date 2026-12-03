// Adjust the package name if your pubspec.yaml name is not "campuscare".
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:campuscare/controllers/auth_controller.dart';
import 'package:campuscare/services/auth_service.dart';
import 'package:campuscare/services/report_api_service.dart';
import 'package:campuscare/views/login_view.dart';
import 'package:campuscare/views/splash_view.dart';

class FakeBackend implements AuthBackend {
  Object? signInError;
  final emails = <String>[];
  var signInCalls = 0;

  @override
  String? get currentUserId => null;

  @override
  Future<String> signInWithPassword(String email, String password) async {
    signInCalls++;
    emails.add(email);
    final err = signInError;
    if (err != null) throw err;
    return 'u1';
  }

  @override
  Future<void> signOut() async {}
}

({AuthController c, FakeBackend backend}) setup() {
  final backend = FakeBackend();
  final api = ReportApiService(
    client: MockClient((req) async => http.Response('[]', 200)),
    baseUrl: 'https://test.supabase.co/rest/v1',
    apiKey: 'pk_test',
    getToken: () async => 'token-1',
  );
  final c = AuthController(AuthService(backend: backend, api: api), navigate: (_) {});
  Get.put<AuthController>(c);
  return (c: c, backend: backend);
}

void main() {
  tearDown(Get.reset);

  group('LoginView', () {
    testWidgets('a bad email shows the validation message and never calls the backend',
        (tester) async {
      final t = setup();
      await tester.pumpWidget(const GetMaterialApp(home: LoginView()));
      await tester.enterText(find.byType(TextField).at(0), 'not-an-email');
      await tester.enterText(find.byType(TextField).at(1), 'pw');
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(t.backend.signInCalls, 0);
    });

    testWidgets('wrong credentials show the safe message from the controller', (tester) async {
      final t = setup();
      t.backend.signInError = const AuthFailure('Incorrect email or password.');
      await tester.pumpWidget(const GetMaterialApp(home: LoginView()));
      await tester.enterText(find.byType(TextField).at(0), 'a@b.c');
      await tester.enterText(find.byType(TextField).at(1), 'bad');
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.text('Incorrect email or password.'), findsOneWidget);
      expect(t.backend.emails, ['a@b.c']);
    });
  });

  group('SplashView', () {
    testWidgets('shows a spinner while restoring', (tester) async {
      setup(); // isRestoring is true by default
      await tester.pumpWidget(const GetMaterialApp(home: SplashView()));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('shows the error and a retry button when restore failed', (tester) async {
      final t = setup();
      t.c.isRestoring.value = false;
      t.c.errorMessage.value = 'No connection. Check your internet and try again.';
      await tester.pumpWidget(const GetMaterialApp(home: SplashView()));
      expect(find.text('No connection. Check your internet and try again.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
