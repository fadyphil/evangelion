enum AppThemeMode {
  light('light'),

  dark('dark'),

  system('system');

  const AppThemeMode(this.storedValue);

  final String storedValue;

  static AppThemeMode? fromStored(String storedValue) => switch (storedValue) {
    'light' => light,
    'dark' => dark,
    'system' => system,
    _ => null,
  };
}
