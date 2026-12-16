import 'package:flutter/material.dart';

import '../../../../core/presentation/l10n/app_translations.dart';
import '../../../../core/presentation/theme.dart';
import '../../domain/entities/accent_color.dart';
import '../../domain/entities/app_language.dart';
import '../../domain/entities/app_theme_style.dart';
import '../../domain/entities/settings_failure.dart';
import '../../domain/entities/storage_usage.dart';
import '../../domain/entities/support_failure.dart';
import '../../domain/entities/clearable_data.dart';
import '../widgets/clear_data_dialog_widget.dart';
import '../widgets/accent_color_picker_widget.dart';
import '../widgets/storage_usage_widget.dart';

/// The text of a [SettingsFailure] shown to the user.
extension SettingsFailureText on SettingsFailure {
  /// The text of this failure in the language of [t].
  String text(Translations t) => switch (this) {
    SettingsFailure.save => t.settings.saveFailed,
  };
}

/// The text of a [SupportFailure] shown to the user.
extension SupportFailureText on SupportFailure {
  /// The text of this failure in the language of [t].
  String text(Translations t) => switch (this) {
    SupportFailure.openMail => t.settings.openMailFailed,
    SupportFailure.openProject => t.settings.openProjectFailed,
  };
}

/// How an [AppLanguage] is named and which translations it uses.
extension AppLanguageTexts on AppLanguage {
  static const String _english = 'English';
  static const String _interslavic = 'Меджусловјанскы';

  /// The name of the language in the language itself, so anyone finds their own.
  String get nativeName => switch (this) {
    AppLanguage.english => _english,
    AppLanguage.interslavic => _interslavic,
  };

  /// The translations of the language.
  AppLocale get appLocale => switch (this) {
    AppLanguage.english => AppLocale.en,
    AppLanguage.interslavic => AppLocale.isv,
  };
}

/// How an [AppThemeStyle] is named and drawn.
extension AppThemeStyleTexts on AppThemeStyle {
  /// The name of the look in the language of [t].
  String text(Translations t) => switch (this) {
    AppThemeStyle.glassLight => t.settings.themes.glassLight,
    AppThemeStyle.glassDark => t.settings.themes.glassDark,
    AppThemeStyle.neumorphicLight => t.settings.themes.neumorphicLight,
    AppThemeStyle.neumorphicDark => t.settings.themes.neumorphicDark,
  };

  /// The surfaces of the look.
  SurfaceStyle get surfaceStyle => switch (this) {
    AppThemeStyle.glassLight || AppThemeStyle.glassDark => SurfaceStyle.glass,
    AppThemeStyle.neumorphicLight || AppThemeStyle.neumorphicDark => SurfaceStyle.neumorphic,
  };

  /// Whether the look is light or dark.
  Brightness get brightness => switch (this) {
    AppThemeStyle.glassLight || AppThemeStyle.neumorphicLight => Brightness.light,
    AppThemeStyle.glassDark || AppThemeStyle.neumorphicDark => Brightness.dark,
  };

  /// The theme of the look with [accent] as the main color.
  ThemeData theme(AccentColor accent) =>
      AppTheme.build(style: surfaceStyle, brightness: brightness, accent: accent.color);
}

/// How an [AccentColor] is named.
extension AccentColorTexts on AccentColor {
  /// The name of the color in the language of [t].
  String text(Translations t) => switch (this) {
    AccentColor.orange => t.settings.colors.orange,
    AccentColor.gold => t.settings.colors.gold,
    AccentColor.olive => t.settings.colors.olive,
    AccentColor.green => t.settings.colors.green,
    AccentColor.teal => t.settings.colors.teal,
    AccentColor.azure => t.settings.colors.azure,
    AccentColor.blue => t.settings.colors.blue,
    AccentColor.indigo => t.settings.colors.indigo,
    AccentColor.violet => t.settings.colors.violet,
    AccentColor.lilac => t.settings.colors.lilac,
    AccentColor.pink => t.settings.colors.pink,
    AccentColor.raspberry => t.settings.colors.raspberry,
    AccentColor.red => t.settings.colors.red,
    AccentColor.coral => t.settings.colors.coral,
    AccentColor.brown => t.settings.colors.brown,
  };
}

/// The texts of the settings widgets in the language of these [Translations].
extension SettingsWidgetTexts on Translations {
  static const int _megabyte = 1024 * 1024;
  static const int _gigabyte = 1024 * _megabyte;
  static const int _gigabyteDigits = 1;

  /// The texts of the line of the space taken.
  StorageUsageTexts get storageUsage => StorageUsageTexts(
    titleText: settings.storage.title,
    usedTextOf: _usedText,
    nearlyFullText: settings.storage.nearlyFull,
    notKeptText: settings.storage.notKept,
  );

  /// The texts of the clear-data dialog.
  ClearDataDialogTexts get clearDataDialog => ClearDataDialogTexts(
    titleText: settings.clearTitle,
    messageText: settings.clearMessage,
    cancelLabel: common.cancel,
    clearLabel: settings.clear,
    labelOf: _clearableLabel,
  );

  /// The name of a look of the app.
  String themeStyleLabel(AppThemeStyle style) => style.text(this);

  /// The name of an accent color.
  String accentColorLabel(AccentColor color) => color.text(this);

  /// The name of a language in that language.
  String languageLabel(AppLanguage language) => language.nativeName;

  String _clearableLabel(ClearableData data) => switch (data) {
    ClearableData.songs => settings.clearSongs,
    ClearableData.covers => settings.clearCovers,
    ClearableData.practice => settings.clearPractice,
    ClearableData.history => settings.clearHistory,
  };

  String _usedText(StorageUsage usage) {
    final String used = _size(usage.usedBytes);
    final String quota = _size(usage.quotaBytes);
    return usage.isQuotaGuessed
        ? settings.storage.usedOfAbout(used: used, quota: quota)
        : settings.storage.usedOf(used: used, quota: quota);
  }

  /// [bytes] in whole megabytes below a gigabyte, else in gigabytes with one digit after the point.
  String _size(int bytes) => bytes < _gigabyte
      ? settings.storage.megabytes(value: (bytes / _megabyte).ceil())
      : settings.storage.gigabytes(value: (bytes / _gigabyte).toStringAsFixed(_gigabyteDigits));
}
