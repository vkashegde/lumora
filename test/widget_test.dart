import 'package:flutter_test/flutter_test.dart';
import 'package:lumora/core/constants/app_constants.dart';

void main() {
  test('App name is Lumora', () {
    expect(AppConstants.appName, 'Lumora');
  });
}
