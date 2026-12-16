
import 'package:flutter_test/flutter_test.dart';
import 'package:eyecare_flutter/main.dart';

void main() {
  testWidgets('EyeCare application can be rendered', (
    WidgetTester tester,
  ) async {
    // Menampilkan aplikasi EyeCare untuk pengujian.
    await tester.pumpWidget(const EyeCareApp());

    // Memastikan aplikasi berhasil dimuat.
    expect(tester.takeException(), isNull);
  });
}
