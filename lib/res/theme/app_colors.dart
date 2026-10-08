import 'package:flutter/material.dart';

/// Every colour the app uses that is not already part of [ColorScheme].
/// Widgets read these through `context.colors`, never through `Colors.x`.
///
/// Add a new colour here (light + dark) instead of hardcoding it in a widget.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.selection,
    required this.selectionStrong,
    required this.danger,
    required this.bubbleMine,
    required this.onBubbleMine,
    required this.bubbleTheirs,
    required this.onBubbleTheirs,
    required this.quoteAccentMine,
    required this.quoteAccentTheirs,
    required this.quoteBgMine,
    required this.quoteBgTheirs,
    required this.metaMine,
    required this.metaTheirs,
    required this.seenTick,
    required this.surfaceMuted,
    required this.searchFill,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.textEmphasis,
    required this.textSecondary,
    required this.textMuted,
    required this.textSubtle,
    required this.iconMuted,
    required this.warningBg,
    required this.warningFg,
    required this.snackbarBg,
    required this.onSnackbar,
    required this.onAvatar,
    required this.avatarPalette,
  });

  /// Links, spinners, "online", unread badge, selection highlight.
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color selection;
  final Color selectionStrong;
  final Color danger;

  // Chat bubbles
  final Color bubbleMine;
  final Color onBubbleMine;
  final Color bubbleTheirs;
  final Color onBubbleTheirs;
  final Color quoteAccentMine;
  final Color quoteAccentTheirs;
  final Color quoteBgMine;
  final Color quoteBgTheirs;
  final Color metaMine;
  final Color metaTheirs;
  final Color seenTick;

  // Surfaces
  final Color surfaceMuted;
  final Color searchFill;

  // Loading skeletons
  final Color skeletonBase;
  final Color skeletonHighlight;

  // Text / icons
  final Color textEmphasis;
  final Color textSecondary;
  final Color textMuted;
  final Color textSubtle;
  final Color iconMuted;

  // Banners / snackbar
  final Color warningBg;
  final Color warningFg;
  final Color snackbarBg;
  final Color onSnackbar;

  // Avatars keep a fixed colour per person in both themes.
  final Color onAvatar;
  final List<Color> avatarPalette;

  static const _avatarPalette = [
    Color(0xFF3F51B5),
    Color(0xFF00897B),
    Color(0xFFE64A19),
    Color(0xFF8E24AA),
    Color(0xFFD81B60),
    Color(0xFF43A047),
    Color(0xFF1E88E5),
    Color(0xFFF57C00),
    Color(0xFF6D4C41),
    Color(0xFF00838F),
  ];

  /// Same values the app used before theming was centralised.
  static final light = AppColors(
    accent: Colors.blue,
    onAccent: Colors.white,
    accentSoft: Colors.blue.withValues(alpha: 0.12),
    selection: Colors.blue.withValues(alpha: 0.1),
    selectionStrong: Colors.blue.withValues(alpha: 0.15),
    danger: Colors.red,
    bubbleMine: Colors.blueAccent,
    onBubbleMine: Colors.white,
    bubbleTheirs: Colors.grey.shade300,
    onBubbleTheirs: Colors.black87,
    quoteAccentMine: Colors.white,
    quoteAccentTheirs: Colors.blueAccent,
    quoteBgMine: Colors.white.withValues(alpha: 0.2),
    quoteBgTheirs: Colors.black.withValues(alpha: 0.06),
    metaMine: Colors.white70,
    metaTheirs: Colors.black45,
    seenTick: Colors.cyanAccent,
    surfaceMuted: Colors.grey.shade200,
    searchFill: Colors.grey.withValues(alpha: 0.18),
    skeletonBase: Colors.grey.shade300,
    skeletonHighlight: Colors.grey.shade100,
    textEmphasis: Colors.black87,
    textSecondary: Colors.grey.shade700,
    textMuted: Colors.grey.shade600,
    textSubtle: Colors.grey.shade500,
    iconMuted: Colors.grey,
    warningBg: Colors.amber.shade100,
    warningFg: Colors.orange,
    snackbarBg: Colors.black,
    onSnackbar: Colors.white,
    onAvatar: Colors.white,
    avatarPalette: _avatarPalette,
  );

  /// Starting point for dark mode; tune after reviewing it on a device.
  static final dark = AppColors(
    accent: Colors.lightBlue.shade300,
    onAccent: Colors.black,
    accentSoft: Colors.lightBlue.shade300.withValues(alpha: 0.18),
    selection: Colors.lightBlue.shade300.withValues(alpha: 0.16),
    selectionStrong: Colors.lightBlue.shade300.withValues(alpha: 0.24),
    danger: Colors.redAccent.shade200,
    bubbleMine: const Color(0xFF2962FF),
    onBubbleMine: Colors.white,
    bubbleTheirs: const Color(0xFF2C2C2E),
    onBubbleTheirs: Colors.white,
    quoteAccentMine: Colors.white,
    quoteAccentTheirs: Colors.lightBlue.shade300,
    quoteBgMine: Colors.white.withValues(alpha: 0.2),
    quoteBgTheirs: Colors.white.withValues(alpha: 0.08),
    metaMine: Colors.white70,
    metaTheirs: Colors.white54,
    seenTick: Colors.cyanAccent,
    surfaceMuted: const Color(0xFF2C2C2E),
    searchFill: Colors.white.withValues(alpha: 0.10),
    skeletonBase: const Color(0xFF2C2C2E),
    skeletonHighlight: const Color(0xFF3A3A3C),
    textEmphasis: Colors.white,
    textSecondary: Colors.grey.shade400,
    textMuted: Colors.grey.shade400,
    textSubtle: Colors.grey.shade500,
    iconMuted: Colors.grey.shade500,
    warningBg: const Color(0xFF3E2F10),
    warningFg: Colors.orange.shade300,
    snackbarBg: const Color(0xFF2C2C2E),
    onSnackbar: Colors.white,
    onAvatar: Colors.white,
    avatarPalette: _avatarPalette,
  );

  @override
  AppColors copyWith({
    Color? accent,
    Color? onAccent,
    Color? accentSoft,
    Color? selection,
    Color? selectionStrong,
    Color? danger,
    Color? bubbleMine,
    Color? onBubbleMine,
    Color? bubbleTheirs,
    Color? onBubbleTheirs,
    Color? quoteAccentMine,
    Color? quoteAccentTheirs,
    Color? quoteBgMine,
    Color? quoteBgTheirs,
    Color? metaMine,
    Color? metaTheirs,
    Color? seenTick,
    Color? surfaceMuted,
    Color? searchFill,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? textEmphasis,
    Color? textSecondary,
    Color? textMuted,
    Color? textSubtle,
    Color? iconMuted,
    Color? warningBg,
    Color? warningFg,
    Color? snackbarBg,
    Color? onSnackbar,
    Color? onAvatar,
    List<Color>? avatarPalette,
  }) {
    return AppColors(
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSoft: accentSoft ?? this.accentSoft,
      selection: selection ?? this.selection,
      selectionStrong: selectionStrong ?? this.selectionStrong,
      danger: danger ?? this.danger,
      bubbleMine: bubbleMine ?? this.bubbleMine,
      onBubbleMine: onBubbleMine ?? this.onBubbleMine,
      bubbleTheirs: bubbleTheirs ?? this.bubbleTheirs,
      onBubbleTheirs: onBubbleTheirs ?? this.onBubbleTheirs,
      quoteAccentMine: quoteAccentMine ?? this.quoteAccentMine,
      quoteAccentTheirs: quoteAccentTheirs ?? this.quoteAccentTheirs,
      quoteBgMine: quoteBgMine ?? this.quoteBgMine,
      quoteBgTheirs: quoteBgTheirs ?? this.quoteBgTheirs,
      metaMine: metaMine ?? this.metaMine,
      metaTheirs: metaTheirs ?? this.metaTheirs,
      seenTick: seenTick ?? this.seenTick,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      searchFill: searchFill ?? this.searchFill,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      textEmphasis: textEmphasis ?? this.textEmphasis,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textSubtle: textSubtle ?? this.textSubtle,
      iconMuted: iconMuted ?? this.iconMuted,
      warningBg: warningBg ?? this.warningBg,
      warningFg: warningFg ?? this.warningFg,
      snackbarBg: snackbarBg ?? this.snackbarBg,
      onSnackbar: onSnackbar ?? this.onSnackbar,
      onAvatar: onAvatar ?? this.onAvatar,
      avatarPalette: avatarPalette ?? this.avatarPalette,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      accentSoft: l(accentSoft, other.accentSoft),
      selection: l(selection, other.selection),
      selectionStrong: l(selectionStrong, other.selectionStrong),
      danger: l(danger, other.danger),
      bubbleMine: l(bubbleMine, other.bubbleMine),
      onBubbleMine: l(onBubbleMine, other.onBubbleMine),
      bubbleTheirs: l(bubbleTheirs, other.bubbleTheirs),
      onBubbleTheirs: l(onBubbleTheirs, other.onBubbleTheirs),
      quoteAccentMine: l(quoteAccentMine, other.quoteAccentMine),
      quoteAccentTheirs: l(quoteAccentTheirs, other.quoteAccentTheirs),
      quoteBgMine: l(quoteBgMine, other.quoteBgMine),
      quoteBgTheirs: l(quoteBgTheirs, other.quoteBgTheirs),
      metaMine: l(metaMine, other.metaMine),
      metaTheirs: l(metaTheirs, other.metaTheirs),
      seenTick: l(seenTick, other.seenTick),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      searchFill: l(searchFill, other.searchFill),
      skeletonBase: l(skeletonBase, other.skeletonBase),
      skeletonHighlight: l(skeletonHighlight, other.skeletonHighlight),
      textEmphasis: l(textEmphasis, other.textEmphasis),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      textSubtle: l(textSubtle, other.textSubtle),
      iconMuted: l(iconMuted, other.iconMuted),
      warningBg: l(warningBg, other.warningBg),
      warningFg: l(warningFg, other.warningFg),
      snackbarBg: l(snackbarBg, other.snackbarBg),
      onSnackbar: l(onSnackbar, other.onSnackbar),
      onAvatar: l(onAvatar, other.onAvatar),
      avatarPalette: t < 0.5 ? avatarPalette : other.avatarPalette,
    );
  }
}
