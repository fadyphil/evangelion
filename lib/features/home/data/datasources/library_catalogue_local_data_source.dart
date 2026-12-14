import 'package:evangelion/features/home/domain/library_book.dart';

final class LibraryCatalogueLocalDataSource {
  const LibraryCatalogueLocalDataSource();

  List<LibraryBook> books() => const <LibraryBook>[
    LibraryBook(
      id: 'psalms',
      nameEn: 'psalms',
      nameAr: 'المزامير',
      category: LibraryCategory.poetry,
      sealed: false,
      bloomArgb: 0x8CE457D6,
      verseCount: 6,
    ),
    LibraryBook(
      id: 'john',
      nameEn: 'john',
      nameAr: 'يوحنا',
      category: LibraryCategory.gospel,
      sealed: false,
      bloomArgb: 0x80F4E3B2,
      verseCount: 5,
    ),
    LibraryBook(
      id: 'genesis',
      nameEn: 'genesis',
      nameAr: 'التكوين',
      category: LibraryCategory.torah,
      sealed: false,
      bloomArgb: 0x80D98E32,
      verseCount: 5,
    ),
    LibraryBook(
      id: 'isaiah',
      nameEn: 'isaiah',
      nameAr: 'إشعياء',
      category: LibraryCategory.prophets,
      sealed: false,
      bloomArgb: 0x808B5CF6,
      verseCount: 4,
    ),
    LibraryBook(
      id: 'acts',
      nameEn: 'acts',
      nameAr: 'أعمال الرسل',
      category: LibraryCategory.history,
      sealed: true,
      bloomArgb: 0x73D3455B,
    ),
    LibraryBook(
      id: 'revelation',
      nameEn: 'revelation',
      nameAr: 'الرؤيا',
      category: LibraryCategory.apocalypse,
      sealed: true,
      bloomArgb: 0x80D3455B,
    ),
  ];
}
