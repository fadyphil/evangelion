import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';
import 'package:evangelion/features/home/domain/library_book.dart';
import 'package:evangelion/features/home/domain/library_catalogue_repository.dart';

final class LoadLibraryCatalogue implements NoParamsUseCase<List<LibraryBook>> {
  const LoadLibraryCatalogue(this._repository);

  final LibraryCatalogueRepository _repository;

  @override
  Future<Result<List<LibraryBook>>> call() => _repository.books();
}
