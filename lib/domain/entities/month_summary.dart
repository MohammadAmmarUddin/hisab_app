class MonthSummary {
  const MonthSummary({
    required this.salaryMinor,
    required this.totalSpentMinor,
  });

  const MonthSummary.empty() : salaryMinor = 0, totalSpentMinor = 0;

  final int salaryMinor;
  final int totalSpentMinor;

  int get remainingMinor => salaryMinor - totalSpentMinor;

  bool get hasSalary => salaryMinor > 0;
}
