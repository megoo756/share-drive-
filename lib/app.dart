import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/core/theme/app_theme.dart';
import 'package:share_drive/shared/providers/app_providers.dart';

class ShareDriveApp extends ConsumerWidget {
  const ShareDriveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router    = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeProvider);
    final locale    = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'Share Drive',
      debugShowCheckedModeBanner: false,
      theme:      AppTheme.light,
      darkTheme:  AppTheme.dark,
      themeMode:  themeMode,
      locale: locale,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('ar', 'EG'),
      ],
      routerConfig: router,
    );
  }
}
