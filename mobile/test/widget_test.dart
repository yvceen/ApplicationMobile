import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/auth_controller.dart';
import 'package:mobile/features/auth/login_screen.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/auth_api_service.dart';
import 'package:mobile/services/auth_storage_service.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('Login screen renders', (WidgetTester tester) async {
    final controller = AuthController(
      authApiService: AuthApiService(apiClient: ApiClient()),
      authStorageService: AuthStorageService(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(authController: controller),
      ),
    );

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
