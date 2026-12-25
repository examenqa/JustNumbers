// Diagnostic entry point only; never used by the distributed application.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'startup_integrity_probe.dart';
import 'startup_cipher_probe.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (args.length < 3) throw ArgumentError('label size mode [previous]');
    final environment = kProfileMode
        ? 'Windows Flutter profile/AOT'
        : 'Windows Flutter release/AOT';
    if (args[2] == 'cipher') {
      await profileCipher(args[0], int.parse(args[1]), environment);
      exit(0);
    }
    await profileStartup(
      label: args[0],
      size: int.parse(args[1]),
      mode: args[2],
      environment: environment,
      previous: {'repeat', 'resume'}.contains(args[2]) ? args[3] : null,
      direct: args.contains('--direct'),
      cacheKiB: args.contains('--cache32') ? 32768 : null,
    );
    exit(0);
  } catch (e, st) {
    stderr.writeln('$e\n$st');
    exit(1);
  }
}
