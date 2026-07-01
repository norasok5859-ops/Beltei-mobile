import 'package:get/get.dart';
import 'package:mad/data/book_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeController extends GetxController {
  final displayName = 'Sreypich'.obs;
  final selectedCategory = categoryAll.obs;
  final searchText = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserName();
  }

  Future<void> loadUserName() async {
    final pref = await SharedPreferences.getInstance();
    final fullName = pref.getString('fullName')?.trim();
    if (fullName == null || fullName.isEmpty) {
      return;
    }
    displayName.value = fullName.split(RegExp(r'\s+')).first;
  }

  List<BookItem> get filteredBooks {
    final books = booksByCategory(selectedCategory.value);
    final query = searchText.value.trim().toLowerCase();
    if (query.isEmpty) {
      return books;
    }

    return books.where((book) {
      return book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query) ||
          book.code.toLowerCase().contains(query);
    }).toList();
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void updateSearch(String value) {
    searchText.value = value;
  }
}
