import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/onboarding_page.dart';
import 'presentation/providers/settings_controller.dart';

class SentinelaApp extends StatelessWidget {
  const SentinelaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final locale = context.watch<LocaleController>();

    return MaterialApp(
      title: 'Sentinela',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: locale.locale,
      supportedLocales: kSupportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final scaled = mq.copyWith(
          textScaler: TextScaler.linear(settings.textScale),
        );
        // Em telas largas (web/desktop) enquadra o app numa largura de
        // celular, centralizado, com fundo e sombra — vira um "preview de
        // dispositivo" profissional em vez de esticar o layout mobile.
        const maxW = 460.0;
        if (mq.size.width <= maxW + 1) {
          return MediaQuery(data: scaled, child: child!);
        }
        final dark = Theme.of(context).brightness == Brightness.dark;
        return ColoredBox(
          color: dark ? const Color(0xFF04070E) : const Color(0xFFD7DEE9),
          child: Center(
            child: Container(
              width: maxW,
              height: mq.size.height,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? 0.6 : 0.20),
                    blurRadius: 48,
                    spreadRadius: 2,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              clipBehavior: Clip.none,
              child: MediaQuery(
                data: scaled.copyWith(size: Size(maxW, mq.size.height)),
                child: child!,
              ),
            ),
          ),
        );
      },
      home: const _RootGate(),
    );
  }
}

/// Decide a primeira tela: onboarding (primeiro uso) ou home.
class _RootGate extends StatefulWidget {
  const _RootGate();

  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> {
  bool? _onboarded;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _onboarded = prefs.getBool('sentinela_onboarded') ?? false);
  }

  @override
  Widget build(BuildContext context) {
    if (_onboarded == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_onboarded!) {
      return OnboardingPage(onDone: () => setState(() => _onboarded = true));
    }
    return const HomePage();
  }
}
