import 'package:material_ui/material_ui.dart';

import '../../../core/formatting.dart';
import '../../../l10n/app_localizations.dart';

class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    super.key,
    required this.month,
    required this.languageCode,
    required this.onPrevious,
    required this.onNext,
    required this.onPickMonth,
    required this.l10n,
  });

  final DateTime month;
  final String languageCode;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onPickMonth;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        children: [
          IconButton(
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
            tooltip: l10n.previousMonth,
          ),
          Expanded(
            child: Semantics(
              button: true,
              label: l10n.selectMonth,
              child: InkWell(
                onTap: onPickMonth,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          monthLabel(month, languageCode),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.arrow_drop_down,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
            tooltip: l10n.nextMonth,
          ),
        ],
      ),
    );
  }
}
