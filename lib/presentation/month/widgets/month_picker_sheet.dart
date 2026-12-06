import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../core/formatting.dart';
import '../../../l10n/app_localizations.dart';

class MonthPickerSheet extends StatefulWidget {
  const MonthPickerSheet({
    super.key,
    required this.selectedMonth,
    required this.firstMonth,
    required this.lastMonth,
  });

  final DateTime selectedMonth;
  final DateTime firstMonth;
  final DateTime lastMonth;

  @override
  State<MonthPickerSheet> createState() => _MonthPickerSheetState();
}

class _MonthPickerSheetState extends State<MonthPickerSheet> {
  late int _year;

  @override
  void initState() {
    super.initState();
    _year = widget.selectedMonth.year;
  }

  bool get _canGoBack => _year > widget.firstMonth.year;

  bool get _canGoForward => _year < widget.lastMonth.year;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final bengali = languageCode == 'bn';

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.selectMonth,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  tooltip: l10n.close,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  onPressed: _canGoBack ? () => setState(() => _year--) : null,
                  icon: const Icon(Icons.chevron_left),
                  tooltip: l10n.previousYear,
                ),
                Expanded(
                  child: Text(
                    yearLabel(_year, bengali: bengali),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _canGoForward
                      ? () => setState(() => _year++)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                  tooltip: l10n.nextYear,
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisExtent: 52,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                final monthNumber = index + 1;
                final month = DateTime(_year, monthNumber);
                final enabled =
                    !month.isBefore(widget.firstMonth) &&
                    !month.isAfter(widget.lastMonth);
                final selected = isSameMonth(month, widget.selectedMonth);

                return Semantics(
                  selected: selected,
                  button: true,
                  child: Material(
                    color: selected
                        ? scheme.primary
                        : enabled
                        ? scheme.surfaceContainerHighest
                        : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: enabled
                          ? () => Navigator.of(context).pop(month)
                          : null,
                      child: Center(
                        child: Text(
                          monthName(_year, monthNumber, languageCode),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected
                                ? scheme.onPrimary
                                : enabled
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant.withValues(
                                    alpha: 0.5,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
