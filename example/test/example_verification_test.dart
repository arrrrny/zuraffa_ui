import 'package:flutter_test/flutter_test.dart';

import 'suites/req_01_08.dart';
import 'suites/req_09_14.dart';
import 'suites/req_15_17.dart';

void main() {
  var passedCount = 0;
  void recordPass() => passedCount++;

  group('zuraffa_ui example verification', () {
    registerReq01To08(onPassed: recordPass);
    registerReq09To14(onPassed: recordPass);
    registerReq15To17(onPassed: recordPass);
  });

  tearDownAll(() {
    if (passedCount == 17) {
      print('ALL CHECKS PASSED');
    } else {
      print('INCOMPLETE: $passedCount/17 requirements passed');
    }
  });
}
