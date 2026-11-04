enum ReadingLanguage {
  english('en'),

  arabic('ar');

  const ReadingLanguage(this.code);

  final String code;

  static ReadingLanguage? fromCode(String code) => switch (code) {
    'en' => english,
    'ar' => arabic,
    _ => null,
  };

  static ReadingLanguage forLocale(String code) => fromCode(code) ?? english;
}
