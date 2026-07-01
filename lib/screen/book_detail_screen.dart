import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/controllers/cart_controller.dart';
import 'package:mad/data/book_data.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.book});

  final BookItem book;

  CartController get cartController {
    if (Get.isRegistered<CartController>()) {
      return Get.find<CartController>();
    }
    return Get.put(CartController(), permanent: true);
  }

  void _addBookToOrder() {
    cartController.addBook(book);
    Get.rawSnackbar(
      messageText: Text(
        '${book.title} was added to your order.',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Color(0xFF333333)),
      ),
      titleText: const Text(
        'Added to order',
        style: TextStyle(color: Color(0xFF202124), fontWeight: FontWeight.w900),
      ),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFFE8E9EF),
      borderWidth: 1,
      borderRadius: 14,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      icon: const Icon(Icons.check_circle_rounded, color: Color(0xFF22A65A)),
      overlayBlur: 0,
      barBlur: 0,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: Get.back,
                    icon: const Icon(Icons.arrow_back_rounded, size: 30),
                    color: const Color(0xFF333333),
                    tooltip: 'Back',
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.favorite_rounded),
                    color: const Color(0xFFE84F5F),
                    iconSize: 30,
                    tooltip: 'Favorite',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: Hero(
                  tag: book.code,
                  child: Container(
                    width: 210,
                    height: 300,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.13),
                          blurRadius: 26,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        book.coverUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  book.accentColor,
                                  Color.lerp(
                                    book.accentColor,
                                    Colors.black,
                                    0.35,
                                  )!,
                                ],
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.menu_book_rounded,
                                color: Colors.white,
                                size: 54,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 34),
              Row(
                children: [
                  _Badge(text: book.category),
                  const Spacer(),
                  const Icon(Icons.star_rounded, color: Color(0xFFFFC928)),
                  const SizedBox(width: 4),
                  Text(
                    book.rating.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Color(0xFF333333),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                book.title,
                style: const TextStyle(
                  color: Color(0xFF222222),
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                book.author,
                style: const TextStyle(
                  color: Color(0xFF8A8A8A),
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _InfoBox(
                      icon: Icons.qr_code_2_rounded,
                      label: 'Book code',
                      value: book.code,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoBox(
                      icon: Icons.sell_outlined,
                      label: 'Price',
                      value: cartController.money(book.price),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text(
                'About this book',
                style: TextStyle(
                  color: Color(0xFF222222),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                book.description,
                style: const TextStyle(
                  color: Color(0xFF666666),
                  fontSize: 16,
                  height: 1.55,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 96),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(24, 10, 24, 24),
        child: SizedBox(
          height: 58,
          child: FilledButton.icon(
            onPressed: _addBookToOrder,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE84F5F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.add_shopping_cart_rounded),
            label: const Text(
              'Add to order',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFE84F5F).withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFE84F5F),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFE84F5F)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF999999),
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF222222),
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
