final class CheerLocalDataSource {
  CheerLocalDataSource();

  final Set<String> _cheered = <String>{};

  Set<String> read() => Set<String>.unmodifiable(_cheered);

  bool add(String userId) => _cheered.add(userId);
}
