import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mvvm_starter/features/auth/presentation/login_view.dart";
import "package:mvvm_starter/features/auth/presentation/login_view_model.dart";

import "../../../helpers/test_auth_harness.dart";

void main() {
  testWidgets("restored login text takes precedence over the initial draft", (
    tester,
  ) async {
    final harness = createTestAuthHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      MaterialApp(
        restorationScopeId: "test_app",
        home: LoginView(
          createViewModel: () =>
              LoginViewModel(authRepository: harness.repository)
                ..nameController.text = "prefilled",
        ),
      ),
    );

    expect(find.text("prefilled"), findsOneWidget);
    await tester.enterText(find.byKey(loginNameFieldKey), "alice");
    await tester.pump();
    await tester.restartAndRestore();
    await tester.pump();

    final field = tester.widget<TextFormField>(find.byKey(loginNameFieldKey));
    expect(field.controller?.text, "alice");
  });
}
