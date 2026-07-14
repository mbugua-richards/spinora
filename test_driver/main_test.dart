import 'package:flutter_driver/flutter_driver.dart';
import 'package:test/test.dart';

void main() {
  group('App', () {
    final circularProgressIndicatorFinder =
        find.byType('CircularProgressIndicator');

    test('app launches', () async {
      final driver = await FlutterDriver.connect();

      await driver.waitFor(
        circularProgressIndicatorFinder,
        timeout: const Duration(seconds: 30),
      );

      await driver.close();
    });
  });
}
