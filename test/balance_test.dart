import 'package:flutter_test/flutter_test.dart';
import 'package:hisab/domain/entities/month_summary.dart';

void main() {
  group('MonthSummary', () {
    test('remaining is salary minus total spent', () {
      const summary = MonthSummary(
        salaryMinor: 500000,
        totalSpentMinor: 125050,
      );
      expect(summary.remainingMinor, 374950);
    });

    test('remaining can be negative', () {
      const summary = MonthSummary(salaryMinor: 10000, totalSpentMinor: 25000);
      expect(summary.remainingMinor, -15000);
    });

    test('empty month starts at zero', () {
      const summary = MonthSummary.empty();
      expect(summary.salaryMinor, 0);
      expect(summary.totalSpentMinor, 0);
      expect(summary.remainingMinor, 0);
      expect(summary.hasSalary, isFalse);
    });
  });
}
