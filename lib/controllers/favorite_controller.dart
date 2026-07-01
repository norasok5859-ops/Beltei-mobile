import 'package:get/get.dart';
import 'package:mad/data/book_data.dart';

class FavoriteController extends GetxController {
  final favoriteBooks = allBooks.toList().obs;

  int get totalFavorites => favoriteBooks.length;

  void removeBook(BookItem book) {
    favoriteBooks.removeWhere((item) => item.code == book.code);
  }

  void restoreBook(BookItem book, int index) {
    final nextIndex = index.clamp(0, favoriteBooks.length);
    favoriteBooks.insert(nextIndex, book);
  }
}
