typedef DropCapText = ({String letter, String rest});

DropCapText splitDropCap(String text) {
  final String trimmed = text.trimLeft();
  if (trimmed.isEmpty) return (letter: '', rest: '');

  final String letter = String.fromCharCode(trimmed.runes.first);
  return (letter: letter, rest: trimmed.substring(letter.length));
}
