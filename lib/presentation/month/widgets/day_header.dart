import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../core/formatting.dart';
import '../../../l10n/app_localizations.dart';

class DayHeader extends StatelessWidget {
  const DayHeader({
    super.key,
    required this.date,
    required this.languageCode,
    required this.l10n,
  });

  final DateTime date;
  final String languageCode;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = dayHeaderLabel(
      date,
      today: dateOnly(DateTime.now()),
      languageCode: languageCode,
      todayLabel: l10n.today,
      yesterdayLabel: l10n.yesterday,
    );

    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8, left: 4, right: 4),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
