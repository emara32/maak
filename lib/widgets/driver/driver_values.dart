import 'package:flutter/material.dart';

/// The choices made on one driver page: switches, ticks and picked options,
/// each stored under a short id.
class DriverValues extends ChangeNotifier {
  DriverValues(Map<String, Object> start) : _values = {...start};

  final Map<String, Object> _values;

  Object? operator [](String id) => _values[id];

  bool isOn(String id) => _values[id] == true;

  void pick(String id, Object value) {
    if (_values[id] == value) return;
    _values[id] = value;
    notifyListeners();
  }

  void flip(String id) => pick(id, !isOn(id));

  /// The values of the page that [context] belongs to.
  static DriverValues of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_ValuesScope>();
    assert(scope != null, 'Put this widget inside a DriverForm.');
    return scope!.notifier!;
  }
}

/// Holds the [DriverValues] of a page.
class DriverForm extends StatefulWidget {
  const DriverForm({super.key, required this.child, this.values = const {}});

  final Map<String, Object> values;
  final Widget child;

  @override
  State<DriverForm> createState() => _DriverFormState();
}

class _DriverFormState extends State<DriverForm> {
  late final DriverValues _values = DriverValues(widget.values);

  @override
  void dispose() {
    _values.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ValuesScope(notifier: _values, child: widget.child);
}

class _ValuesScope extends InheritedNotifier<DriverValues> {
  const _ValuesScope({required super.notifier, required super.child});
}

/// Shows [child] while the choice [id] is one of [values].
class When extends StatelessWidget {
  const When(this.id, this.values, {super.key, required this.child});

  final String id;
  final List<Object> values;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      values.contains(DriverValues.of(context)[id])
          ? child
          : const SizedBox.shrink();
}
