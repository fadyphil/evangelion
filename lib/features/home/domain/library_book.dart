import 'package:freezed_annotation/freezed_annotation.dart';

part 'library_book.freezed.dart';

enum LibraryCategory { poetry, gospel, torah, prophets, history, apocalypse }

@freezed
final class LibraryBook with _$LibraryBook {
  const LibraryBook({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.category,
    required this.sealed,
    required this.bloomArgb,
    this.verseCount,
  });

  final String id;

  final String nameEn;

  final String nameAr;

  final LibraryCategory category;

  final bool sealed;

  final int bloomArgb;

  final int? verseCount;
}
