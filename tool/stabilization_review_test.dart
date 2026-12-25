// Compatibility entry point: desired-behavior regressions now replace probes.
import '../test/stabilization/regressions_test.dart' as regressions;
import '../test/lan_client_regression_test.dart' as lan;
import '../test/pairing_identity_regression_test.dart' as pairing;

void main() {
  regressions.main();
  lan.main();
  pairing.main();
}
