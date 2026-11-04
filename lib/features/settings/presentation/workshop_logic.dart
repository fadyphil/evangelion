library;

import 'package:evangelion/core/domain/entities/app_theme_mode.dart';

bool daylightOnFor(AppThemeMode mode) => mode == AppThemeMode.light;

const String kPreviewTextEnglish = 'The Lord is my shepherd…';

const String kPreviewTextArabic = 'الرب راعي…';

String previewTextFor({required bool isArabic}) =>
    isArabic ? kPreviewTextArabic : kPreviewTextEnglish;

const String kRestoreGlyph = '↺';

const Duration kRestoreToastDuration = Duration(milliseconds: 1800);

const String kShadersVersion = 'aurora.frag v8';

const String kTokensVersion = 'lumen v1.2';
