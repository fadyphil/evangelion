import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/features/home/data/datasources/library_catalogue_local_data_source.dart';
import 'package:evangelion/features/home/domain/library_book.dart';
import 'package:evangelion/features/home/domain/library_catalogue_repository.dart';

final class LibraryCatalogueRepositoryImpl
    implements LibraryCatalogueRepository {
  const LibraryCatalogueRepositoryImpl(this._dataSource);

  final LibraryCatalogueLocalDataSource _dataSource;

  @override
  Future<Result<List<LibraryBook>>> books() async {
    return Result<List<LibraryBook>>.of(
      List<LibraryBook>.unmodifiable(_dataSource.books()),
    );
  }
}
