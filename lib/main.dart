import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'core/services/ad_service.dart';
import 'core/services/billing_service.dart';
import 'core/services/subscription_service.dart';
import 'core/theme/app_theme.dart';
import 'features/navigation/app_router.dart';
import 'l10n/app_localizations.dart';
import 'core/network/supabase_client.dart';
import 'features/settings/presentation/settings_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  try {
    await AppSupabase.initialize().timeout(const Duration(seconds: 5));
  } catch (e) {
    debugPrint('[main] Supabase init skipped/error: $e');
  }
  try {
    await SubscriptionService.instance.init().timeout(const Duration(seconds: 3));
  } catch (e) {
    debugPrint('[main] Subscription init error: $e');
  }
  try {
    await BillingService.instance.initialize().timeout(const Duration(seconds: 3));
  } catch (e) {
    debugPrint('[main] Billing init error: $e');
  }
  AdService.instance.initialize();
  runApp(
    const ProviderScope(
      child: DeutschFastApp(),
    ),
  );
}

class DeutschFastApp extends ConsumerWidget {
  const DeutschFastApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);

    return MaterialApp.router(
      title: 'Hoppla!',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.lightTheme,
      themeMode: ThemeMode.light,
      routerConfig: appRouter,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: settings.locale,
    );
  }
}
