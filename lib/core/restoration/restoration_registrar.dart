import "package:flutter/widgets.dart";

/// Gives a ViewModel access to the owning State's registration callback.
final class RestorationRegistrar {
  const RestorationRegistrar(this.register);

  /// Registers a property under a stable ID in the current restoration bucket.
  final void Function(RestorableProperty<Object?> property, String id) register;
}
