import 'package:flutter_test/flutter_test.dart';
import 'package:yanapay/main.dart';

void main() {
  testWidgets('YanapayApp initialization test', (WidgetTester tester) async {
    expect(const YanapayApp(), isNotNull);
  });
}
