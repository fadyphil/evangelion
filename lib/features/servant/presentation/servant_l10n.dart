library;

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

final Map<String, DateFormat> _dayFormatters = <String, DateFormat>{};

DateFormat _dayFormatterFor(String locale) =>
    _dayFormatters.putIfAbsent(locale, () => DateFormat.MMMMEEEEd(locale));

@visibleForTesting
DateFormat? debugDayFormatter(String locale) => _dayFormatters[locale];

String servantDayLabel(BuildContext context, DateTime date) =>
    _dayFormatterFor(Localizations.localeOf(context).toString()).format(date);
