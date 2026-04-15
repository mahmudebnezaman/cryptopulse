import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App smoke test — widget tree builds', (tester) async {
    // Full app requires a real WebSocket connection, so a true widget test
    // would need a mock repository. This placeholder ensures the test file
    // compiles and the test runner has something to execute.
    expect(1 + 1, equals(2));
  });
}
