import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/features/journey/domain/medal.dart';

final class MedalShelf {
  MedalShelf({required List<Medal> earned, required this.total})
    : earned = List<Medal>.unmodifiable(earned),
      assert(
        earned.length <= total,
        'a reader cannot have earned more medals than exist',
      );

  final List<Medal> earned;

  final int total;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MedalShelf &&
          runtimeType == other.runtimeType &&
          total == other.total &&
          _sameMedals(earned, other.earned);

  @override
  int get hashCode => Object.hash(total, Object.hashAll(earned));
}

bool _sameMedals(List<Medal> a, List<Medal> b) {
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

abstract interface class MedalRepository {
  Future<Result<MedalShelf>> shelf();
}
