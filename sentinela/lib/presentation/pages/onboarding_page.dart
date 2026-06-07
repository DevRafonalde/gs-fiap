import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Onboarding de 3 passos exibido no primeiro uso (i18n PT/EN/ES/FR).
class OnboardingPage extends StatefulWidget {
  final VoidCallback onDone;
  const OnboardingPage({super.key, required this.onDone});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    (icon: LucideIcons.satellite, title: 'ob1_title', text: 'ob1_text'),
    (icon: LucideIcons.bellRing, title: 'ob2_title', text: 'ob2_text'),
    (icon: LucideIcons.camera, title: 'ob3_title', text: 'ob3_text'),
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sentinela_onboarded', true);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final last = _page == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(onPressed: _finish, child: Text(s.t('skip'))),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) {
                  final sl = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [
                              AppColors.primary.withValues(alpha: 0.25),
                              AppColors.primary2.withValues(alpha: 0.12),
                            ]),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(sl.icon, size: 52, color: AppColors.primary),
                        ),
                        const SizedBox(height: 32),
                        Text(s.t(sl.title),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 23, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 14),
                        Text(s.t(sl.text),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 14.5,
                                height: 1.5,
                                color: Theme.of(context).hintColor)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page ? AppColors.primary : Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (last) {
                      _finish();
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  child: Text(last ? s.t('start') : s.t('next')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
