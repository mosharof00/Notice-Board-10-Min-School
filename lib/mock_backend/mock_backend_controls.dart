import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum MockAction { failNextLoad, failNextSave, returnEmptyList }

final mockBackendControlsProvider = Provider<MockBackendControls>((ref) {
  final controls = MockBackendControls();
  ref.onDispose(controls.dispose);
  return controls;
});

/// A switch stays armed until a matching request uses it.
class MockBackendControls {
  final _actions = ValueNotifier<Set<MockAction>>(const {});

  ValueListenable<Set<MockAction>> get actions => _actions;

  void setArmed(MockAction action, {required bool armed}) {
    final next = {..._actions.value};
    final changed = armed ? next.add(action) : next.remove(action);
    if (changed) _actions.value = Set.unmodifiable(next);
  }

  bool consume(MockAction action) {
    if (!_actions.value.contains(action)) return false;

    setArmed(action, armed: false);
    return true;
  }

  void dispose() => _actions.dispose();
}
