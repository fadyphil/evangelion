library;

bool isRenderableText(String value) {
  final List<int> units = value.codeUnits;
  for (int i = 0; i < units.length; i++) {
    final int unit = units[i];
    if (_isHighSurrogate(unit)) {
      if (i + 1 >= units.length || !_isLowSurrogate(units[i + 1])) {
        return false;
      }

      i++;
    } else if (_isLowSurrogate(unit)) {
      return false;
    }
  }
  return true;
}

String? renderableTextOrNull(String value) =>
    isRenderableText(value) ? value : null;

String renderableTextOrEmpty(String value) =>
    isRenderableText(value) ? value : '';

bool _isHighSurrogate(int unit) => unit >= 0xD800 && unit <= 0xDBFF;

bool _isLowSurrogate(int unit) => unit >= 0xDC00 && unit <= 0xDFFF;
