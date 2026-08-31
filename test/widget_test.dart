import 'package:flutter_test/flutter_test.dart';

import 'package:ruralcompany/util/format.dart';

void main() {
  test('rupees formats with Indian grouping', () {
    expect(rupees(249), '₹249');
    expect(rupees(1240), '₹1,240');
    expect(rupees(123456), '₹1,23,456');
  });
}
