final class FrameStats {
  factory FrameStats({required String label, required Iterable<int> samples}) =>
      FrameStats._(label, List<int>.of(samples)..sort());

  const FrameStats._(this.label, this._sorted);

  final String label;

  final List<int> _sorted;

  int get count => _sorted.length;

  int get p50 => _percentile(50);

  int get p95 => _percentile(95);

  int get worst => _sorted.isEmpty ? 0 : _sorted.last;

  double get mean {
    if (_sorted.isEmpty) return 0;
    int total = 0;
    for (final int sample in _sorted) {
      total += sample;
    }
    return total / _sorted.length;
  }

  String describe() =>
      '$label count=$count p50=${_millis(p50)} p95=${_millis(p95)} '
      'worst=${_millis(worst)} mean=${_millis(mean)}';

  int _percentile(int percentile) {
    if (_sorted.isEmpty) return 0;
    final int rank = (percentile * _sorted.length / 100).ceil();
    return _sorted[rank - 1];
  }

  static String _millis(num micros) =>
      '${(micros / 1000).toStringAsFixed(1)}ms';
}
