import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../providers/settings_controller.dart';

/// Resolve a cor de uma severidade respeitando o modo daltonico.
Color severityColor(BuildContext context, FireSeverity s) {
  final cb = context.read<SettingsController>().colorBlind;
  switch (s) {
    case FireSeverity.baixa:
      return cb ? AppColors.cbLow : AppColors.sevLow;
    case FireSeverity.moderada:
      return cb ? AppColors.cbMod : AppColors.sevMod;
    case FireSeverity.alta:
      return cb ? AppColors.cbHigh : AppColors.sevHigh;
    case FireSeverity.critica:
      return cb ? AppColors.cbCrit : AppColors.sevCrit;
  }
}

/// Cartao com profundidade (glass no escuro, sombra suave no claro) e
/// feedback de toque (escala + ripple + haptico) quando interativo.
class GlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final card = Theme.of(context).cardTheme;
    final interactive = widget.onTap != null;

    final visual = ClipRRect(
      borderRadius: BorderRadius.circular(Tokens.rLg),
      child: BackdropFilter(
        filter: dark
            ? ImageFilter.blur(sigmaX: 8, sigmaY: 8)
            : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
        child: Container(
          padding: widget.padding,
          decoration: BoxDecoration(
            color: card.color,
            borderRadius: BorderRadius.circular(Tokens.rLg),
            border: Border.all(
              color: dark
                  ? Colors.white.withValues(alpha: 0.07)
                  : const Color(0x12101828),
            ),
            boxShadow: [
              BoxShadow(
                color: dark
                    ? Colors.black.withValues(alpha: _pressed ? 0.18 : 0.35)
                    : Color(_pressed ? 0x0C141E3C : 0x16141E3C),
                blurRadius: _pressed ? 10 : 20,
                offset: Offset(0, _pressed ? 4 : 9),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );

    if (!interactive) return visual;

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(Tokens.rLg),
          onHighlightChanged: (h) => setState(() => _pressed = h),
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onTap!();
          },
          child: visual,
        ),
      ),
    );
  }
}

/// Embrulho que dá feedback de toque (escala + haptico) a qualquer widget
/// interativo que não seja um GlassCard (tiles, linhas, KPIs, etc.).
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.97,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap!();
      },
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Titulo de secao com icone opcional.
class SectionTitle extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color? iconColor;
  const SectionTitle(this.text, {super.key, this.icon, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 6, 2, 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: iconColor ?? AppColors.accent),
            const SizedBox(width: 8),
          ],
          Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Numero que sobe com animacao (count-up) ao aparecer.
class AnimatedCounter extends StatelessWidget {
  final num value;
  final String suffix;
  final TextStyle? style;
  const AnimatedCounter(this.value, {super.key, this.suffix = '', this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text(
        '${v.round()}$suffix',
        style: style ??
            const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
      ),
    );
  }
}

/// Bloco de esqueleto (shimmer) para estados de carregamento.
class SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: dark ? const Color(0xFF1A2336) : const Color(0xFFE4EAF4),
      highlightColor: dark ? const Color(0xFF243049) : const Color(0xFFF3F6FC),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

/// Lista de cartoes-esqueleto.
class SkeletonList extends StatelessWidget {
  final int count;
  const SkeletonList({super.key, this.count = 5});
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, __) => const Row(
        children: [
          SkeletonBox(width: 42, height: 42, radius: 13),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 160, height: 13),
                SizedBox(height: 8),
                SkeletonBox(width: 110, height: 11),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Selo de frescor do dado: "atualizado há X min".
String freshnessLabel(BuildContext context, DateTime updatedAt, String Function(String) t) {
  final mins = DateTime.now().difference(updatedAt).inMinutes;
  if (mins <= 0) return t('updated_now');
  return t('updated_min_ago').replaceAll('{m}', '$mins');
}

/// SnackBar com acao "Desfazer" + feedback haptico.
void showUndoSnack(
  BuildContext context, {
  required String message,
  required String undoLabel,
  required VoidCallback onUndo,
}) {
  HapticFeedback.lightImpact();
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: undoLabel, onPressed: onUndo),
        duration: const Duration(seconds: 4),
      ),
    );
}
