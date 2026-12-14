import 'package:evangelion/features/journey/domain/medal.dart';
import 'package:evangelion/features/journey/domain/medal_repository.dart';

class MedalLocalDataSource {
  MedalLocalDataSource()
    : _shelf = MedalShelf(
        earned: const <Medal>[
          Medal.firstLight,
          Medal.psalmist,
          Medal.streakSeven,
          Medal.john,
        ],
        total: 12,
      );

  final MedalShelf _shelf;

  MedalShelf shelf() => _shelf;
}
