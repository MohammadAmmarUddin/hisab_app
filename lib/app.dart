import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'data/expense_repository.dart';
import 'data/month_repository.dart';
import 'l10n/app_localizations.dart';
import 'presentation/month/month_page.dart';
import 'presentation/settings/settings_controller.dart';

class HisabApp extends StatelessWidget {
  const HisabApp({
    super.key,
    required this.monthRepository,
    required this.expenseRepository,
    required this.settingsController,
  });

  final MonthRepository monthRepository;
  final ExpenseRepository expenseRepository;
  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settingsController.themeMode,
          locale: settingsController.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: MonthPage(
            monthRepository: monthRepository,
            expenseRepository: expenseRepository,
            settingsController: settingsController,
          ),
        );
      },
    );
  }
}
