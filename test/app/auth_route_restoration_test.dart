import "dart:convert";
import "dart:io";

import "package:drift/native.dart";
import "package:easy_localization/easy_localization.dart";
import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mvvm_starter/app/app.dart";
import "package:mvvm_starter/app/di.dart";
import "package:mvvm_starter/app/router.dart";
import "package:mvvm_starter/core/database/app_database.dart";
import "package:mvvm_starter/features/auth/presentation/login_view.dart";
import "package:mvvm_starter/features/auth/presentation/signup_view.dart";

void main() {
  tearDown(locator.reset);

  testWidgets("Back keeps the login draft and a new signup starts empty", (
    tester,
  ) async {
    await _mountApp(tester);
    await tester.enterText(find.byKey(loginNameFieldKey), "login draft");
    await _openSignup(tester);
    await tester.enterText(find.byKey(signupNameFieldKey), "discarded signup");
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(_text(tester, loginNameFieldKey), "login draft");
    await _openSignup(tester);
    expect(_text(tester, signupNameFieldKey), isEmpty);
  });

  testWidgets("a fresh app restores Signup, then Back restores Login", (
    tester,
  ) async {
    await _mountApp(tester);
    await tester.enterText(find.byKey(loginNameFieldKey), "first draft");
    await _openSignup(tester);
    await tester.enterText(find.byKey(signupNameFieldKey), "second draft");
    await tester.pumpAndSettle();

    // Only Flutter's serialized restoration data crosses the simulated restart.
    final saved = await tester.getRestorationData();
    await tester.pumpWidget(const SizedBox.shrink());
    await locator.reset();
    await tester.restoreFrom(saved);
    await _mountApp(tester);

    expect(_text(tester, signupNameFieldKey), "second draft");
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_text(tester, loginNameFieldKey), "first draft");
  });
}

Future<void> _mountApp(WidgetTester tester) async {
  setupDependencies(database: AppDatabase(NativeDatabase.memory()));
  const english = Locale("en", "US");
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [english],
      startLocale: english,
      saveLocale: false,
      path: "assets/translations",
      assetLoader: const _TestAssetLoader(),
      child: MvvmStarterApp(routerConfig: locator<RouterService>().router),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openSignup(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(TextButton, "auth.signup.cta".tr()));
  await tester.pumpAndSettle();
  expect(find.byKey(signupNameFieldKey), findsOneWidget);
}

String _text(WidgetTester tester, Key fieldKey) =>
    tester.widget<TextFormField>(find.byKey(fieldKey)).controller!.text;

final class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async {
    final file = File("$path/${locale.toLanguageTag()}.json");
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}
