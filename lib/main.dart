import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/app_theme.dart';
import 'data/app_database.dart';
import 'data/expense_repository.dart';
import 'data/month_repository.dart';
import 'data/settings_repository.dart';
import 'presentation/settings/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await initializeDateFormatting();
    final database = await AppDatabase.open();
    final settings = await SettingsController.load(
      SqliteSettingsRepository(database.db),
    );
    runApp(
      HisabApp(
        monthRepository: SqliteMonthRepository(database.db),
        expenseRepository: SqliteExpenseRepository(database.db),
        settingsController: settings,
      ),
    );
  } catch (_) {
    runApp(const StartupFailureApp());
  }
}

class StartupFailureApp extends StatelessWidget {
  const StartupFailureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 52),
                  const SizedBox(height: 16),
                  const Text(
                    'Could not open your data.\nPlease restart the app.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'আপনার তথ্য খোলা যায়নি।\nঅ্যাপটি আবার চালু করুন।',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
