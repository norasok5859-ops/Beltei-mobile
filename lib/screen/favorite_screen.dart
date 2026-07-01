import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/controllers/favorite_controller.dart';
import 'package:mad/controllers/main_controller.dart';
import 'package:mad/data/book_data.dart';
import 'package:mad/widgets/book_card.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  FavoriteController get controller {
    if (Get.isRegistered<FavoriteController>()) {
      return Get.find<FavoriteController>();
    }
    return Get.put(FavoriteController(), permanent: true);
  }

  void _browseBooks() {
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().changeTab(0);
    }
  }

  void _showUndo(BookItem book, int index, FavoriteController controller) {
    Get.snackbar(
      'Removed',
      '${book.title} was removed from favorites.',
      snackPosition: SnackPosition.BOTTOM,
      mainButton: TextButton(
        onPressed: () {
          controller.restoreBook(book, index);
          Get.closeCurrentSnackbar();
        },
        child: const Text(
          'Undo',
          style: TextStyle(
            color: Color(0xFFE84F5F),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoriteController = controller;

    return Obx(() {
      final books = favoriteController.favoriteBooks.toList();

      return Scaffold(
        backgroundColor: const Color(0xFFFBFBFC),
        body: SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 28, 18, 28),
            itemCount: books.isEmpty ? 2 : books.length + 1,
            separatorBuilder: (context, index) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _FavoriteHeader(
                  totalFavorites: favoriteController.totalFavorites,
                );
              }

              if (books.isEmpty) {
                return _EmptyFavorites(onBrowseBooks: _browseBooks);
              }

              final bookIndex = index - 1;
              final book = books[bookIndex];

              return _SwipeRemoveBookTile(
                book: book,
                onDismissed: () {
                  favoriteController.removeBook(book);
                  _showUndo(book, bookIndex, favoriteController);
                },
              );
            },
          ),
        ),
      );
    });
  }
}

class _FavoriteHeader extends StatelessWidget {
  const _FavoriteHeader({required this.totalFavorites});

  final int totalFavorites;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'ចូលចិត្ត',
              style: TextStyle(
                color: Color(0xFF202124),
                fontSize: 30,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4EA),
              borderRadius: BorderRadius.circular(19),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.favorite_rounded,
                  color: Color(0xFFE84F5F),
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  '$totalFavorites',
                  style: const TextStyle(
                    color: Color(0xFFE84F5F),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SwipeRemoveBookTile extends StatelessWidget {
  const _SwipeRemoveBookTile({required this.book, required this.onDismissed});

  final BookItem book;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('favorite-${book.code}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: const _DeleteBackground(),
      child: HorizontalBookTile(book: book),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 22),
      decoration: BoxDecoration(
        color: const Color(0xFFE84F5F),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_outline_rounded, color: Colors.white, size: 28),
          SizedBox(height: 4),
          Text(
            'Remove',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites({required this.onBrowseBooks});

  final VoidCallback onBrowseBooks;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Column(
        children: [
          Container(
            height: 76,
            width: 76,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4EA),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              color: Color(0xFFE84F5F),
              size: 38,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No favorite books',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'Books you remove will disappear from this list.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF737782)),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onBrowseBooks,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE84F5F),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.storefront_rounded),
              label: const Text(
                'Browse books',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
