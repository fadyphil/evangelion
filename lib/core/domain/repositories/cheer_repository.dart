import 'package:evangelion/core/common/result.dart';

abstract interface class CheerRepository {
  Future<Result<Set<String>>> cheeredUserIds();

  Future<Result<void>> cheer(String userId);
}
