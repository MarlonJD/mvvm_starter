# Restorable MVVM

Use Login and Signup as the reference for a form whose draft should return when the operating system recreates the app. Restoration lives in this application's `lib/core/restoration/` module.

## Choose the fields

| State | Owner and lifetime |
| --- | --- |
| Unsubmitted form input, selected step, temporary filter | A restorable property in the screen's ViewModel |
| Loading flag, validation error, in-flight submit | Ordinary ViewModel state. A recreated screen starts idle. |
| Saved draft, user record, durable preference | The repository and its durable store |
| Account session and credentials | The session services and their designated storage |

Have the screen's ViewModel implement `RestorableViewModel` when a draft or other UI state should return. Give each restorable value one field. The view and its commands use that same field. Register it under a stable ID within the screen's restoration scope. For a scalar that the view observes, expose the read-only `ValueListenable` and update the value through a ViewModel command.

## Login example

The [Login ViewModel](../../../lib/features/auth/presentation/login_view_model.dart) owns the editable name. Its public controller returns the controller held by the property. The text field edits it directly, and the login command reads `nameController.text`.

```dart
final _name = AppRestorableTextEditingController();

TextEditingController get nameController => _name.value;

@override
void registerRestorableProperties(RestorationRegistrar registrar) {
  registrar.register(_name, "name");
}
```

The [Login view](../../../lib/features/auth/presentation/login_view.dart) receives a factory from the router. Its `State` keeps the ViewModel for the lifetime of that route, including rebuilds and visits to child routes.

```dart
late final LoginViewModel viewModel = widget.createViewModel();

@override
String get restorationId => "login_view";

@override
void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
  viewModel.registerRestorableProperties(
    RestorationRegistrar(registerForRestoration),
  );
}
```

Flutter may call `restoreState` more than once. Register the same properties on every call. The screen disposes its ViewModel when removed, and the ViewModel disposes the properties it owns. An initial controller value supplies a draft for a fresh form. A saved value takes precedence during restoration.

A wizard ViewModel can expose its current step to a `ValueListenableBuilder<int>` through a read-only getter.

```dart
final _step = RestorableIntNotifier(0);
ValueListenable<int> get step => _step.listenable;
void nextStep() => _step.value++;
```

Register `_step` under `"step"` and dispose it alongside the other owned properties. The widget listens to `step` and calls `nextStep`.

## App configuration and acceptance

- The [app](../../../lib/app/app.dart) and [router](../../../lib/app/router.dart) each declare a stable restoration scope. The iOS [Flutter view controller](../../../ios/Runner/Base.lproj/Main.storyboard) also has a native restoration identifier.
- Type different drafts into Login and Signup. Back must reveal the underlying Login draft. Opening Signup again must start empty.
- Recreate the app and router with the saved Flutter restoration data. Signup must reopen with its draft, and Back must reveal the earlier Login draft. A restored draft waits for the user's next command.

The [route tests](../../../test/app/auth_route_restoration_test.dart) exercise the production screen factories. The [Login field test](../../../test/features/auth/presentation/login_restoration_test.dart) checks that the saved draft wins over a prefilled value.
