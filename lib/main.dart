import 'package:flutter/material.dart';

import 'presentation/security_gate.dart';
import 'security/security_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final security = SecurityController();
  runApp(SecurityApp(controller: security));
  await security.initialize();
}
