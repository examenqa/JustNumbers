import 'package:flutter/widgets.dart';

import '../security/security_controller.dart';

final class SecurityScope extends InheritedNotifier<SecurityController> {
  const SecurityScope({
    super.key,
    required SecurityController controller,
    required super.child,
  }) : super(notifier: controller);

  static SecurityController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SecurityScope>()!.notifier!;

  static SecurityController? maybeRead(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SecurityScope>()?.notifier;

  static SecurityController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SecurityScope>()!.notifier!;
}
