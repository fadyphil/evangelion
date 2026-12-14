import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/features/home/domain/library_book.dart';

abstract interface class LibraryCatalogueRepository {
  Future<Result<List<LibraryBook>>> books();
}
