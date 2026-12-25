import 'package:flutter/widgets.dart';

/// Owns the test session until Flutter unmounts the fixture, before timer checks.
/// Ordinary addTearDown callbacks run after those widget invariants.
class ControllerTestHost extends StatefulWidget {
  const ControllerTestHost({
    super.key,
    required this.onDispose,
    required this.child,
  });
  final VoidCallback onDispose;
  final Widget child;
  @override
  State<ControllerTestHost> createState() => _ControllerTestHostState();
}

class _ControllerTestHostState extends State<ControllerTestHost> {
  @override
  Widget build(BuildContext context) => widget.child;
  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }
}
