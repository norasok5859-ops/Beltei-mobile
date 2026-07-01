import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/controllers/cart_controller.dart';
import 'package:mad/controllers/main_controller.dart';
import 'package:mad/data/book_data.dart';
import 'package:mad/screen/order_history_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  CartController get controller {
    if (Get.isRegistered<CartController>()) {
      return Get.find<CartController>();
    }
    return Get.put(CartController(), permanent: true);
  }

  void _browseBooks() {
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().changeTab(0);
    }
  }

  Future<void> _checkout(CartController controller) async {
    final receipt = await controller.checkout();
    if (receipt == null) {
      return;
    }

    Get.dialog(
      _CheckoutReceiptDialog(controller: controller, receipt: receipt),
    );
  }

  void _openHistory() {
    Get.to(() => const OrderHistoryScreen());
  }

  @override
  Widget build(BuildContext context) {
    final cartController = controller;

    return Obx(() {
      final cartBooks = cartController.cartBooks;
      final totalItems = cartController.totalItems;
      final isCheckingOut = cartController.isCheckingOut.value;
      final hasItems = cartBooks.isNotEmpty;

      return Scaffold(
        backgroundColor: const Color(0xFFF6F7FB),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _OrderHeader(
                  totalItems: totalItems,
                  receiptCount: cartController.receiptHistory.length,
                  onHistory: _openHistory,
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: hasItems
                      ? _FilledOrder(
                          books: cartBooks,
                          controller: cartController,
                        )
                      : _EmptyOrder(onBrowseBooks: _browseBooks),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: hasItems
            ? SafeArea(
                minimum: const EdgeInsets.fromLTRB(20, 6, 20, 18),
                child: SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: isCheckingOut
                        ? null
                        : () => _checkout(cartController),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFE84F5F),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFE9BDC3),
                      disabledForegroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: isCheckingOut
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.lock_outline_rounded),
                    label: Text(
                      isCheckingOut
                          ? 'Processing order...'
                          : 'Checkout ${cartController.money(cartController.total)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              )
            : null,
      );
    });
  }
}

class _OrderHeader extends StatelessWidget {
  const _OrderHeader({
    required this.totalItems,
    required this.receiptCount,
    required this.onHistory,
  });

  final int totalItems;
  final int receiptCount;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order',
                style: TextStyle(
                  color: Color(0xFF202124),
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Review items, delivery, and payment.',
                style: TextStyle(color: Color(0xFF737782), fontSize: 15),
              ),
            ],
          ),
        ),
        _HistoryButton(receiptCount: receiptCount, onPressed: onHistory),
        const SizedBox(width: 8),
        _ItemCounter(totalItems: totalItems),
      ],
    );
  }
}

class _HistoryButton extends StatelessWidget {
  const _HistoryButton({required this.receiptCount, required this.onPressed});

  final int receiptCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      width: 42,
      child: IconButton.filledTonal(
        onPressed: onPressed,
        icon: Badge(
          isLabelVisible: receiptCount > 0,
          label: Text('$receiptCount'),
          child: const Icon(Icons.receipt_long_outlined),
        ),
        tooltip: 'Order history',
      ),
    );
  }
}

class _FilledOrder extends StatelessWidget {
  const _FilledOrder({required this.books, required this.controller});

  final List<BookItem> books;
  final CartController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 18),
      children: [
        const _SectionTitle(title: 'Items'),
        const SizedBox(height: 10),
        for (final book in books) ...[
          _CartItem(
            book: book,
            quantity: controller.quantities[book.code] ?? 0,
            lineTotal: controller.money(
              book.price * (controller.quantities[book.code] ?? 0),
            ),
            price: controller.money(book.price),
            onDecrease: () => controller.changeQuantity(book, -1),
            onIncrease: () => controller.changeQuantity(book, 1),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 2),
        const _CheckoutInfoCard(
          icon: Icons.location_on_outlined,
          title: 'Delivery address',
          subtitle: 'BELTEI International University, Phnom Penh',
          action: 'Edit',
        ),
        const SizedBox(height: 12),
        const _CheckoutInfoCard(
          icon: Icons.credit_card_rounded,
          title: 'Payment method',
          subtitle: 'Cash on delivery',
          action: 'Change',
        ),
        const SizedBox(height: 12),
        _SummaryBox(controller: controller),
      ],
    );
  }
}

class _ItemCounter extends StatelessWidget {
  const _ItemCounter({required this.totalItems});

  final int totalItems;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE4EA),
        borderRadius: BorderRadius.circular(21),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.shopping_bag_rounded,
            color: Color(0xFFE84F5F),
            size: 18,
          ),
          const SizedBox(width: 7),
          Text(
            '$totalItems',
            style: const TextStyle(
              color: Color(0xFFE84F5F),
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF202124),
        fontSize: 17,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _CartItem extends StatelessWidget {
  const _CartItem({
    required this.book,
    required this.quantity,
    required this.price,
    required this.lineTotal,
    required this.onDecrease,
    required this.onIncrease,
  });

  final BookItem book;
  final int quantity;
  final String price;
  final String lineTotal;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E9EF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 62,
              height: 88,
              child: Image.network(
                book.coverUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return DecoratedBox(
                    decoration: BoxDecoration(color: book.accentColor),
                    child: const Icon(Icons.menu_book, color: Colors.white),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF202124),
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    height: 1.18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF8A8F99)),
                ),
                const SizedBox(height: 8),
                Text(
                  price,
                  style: const TextStyle(
                    color: Color(0xFFE84F5F),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                _QuantityStepper(
                  quantity: quantity,
                  onDecrease: onDecrease,
                  onIncrease: onIncrease,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            lineTotal,
            style: const TextStyle(
              color: Color(0xFF202124),
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      width: 108,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F8),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          _QuantityButton(icon: Icons.remove, onPressed: onDecrease),
          Expanded(
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          _QuantityButton(icon: Icons.add, onPressed: onIncrease),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      width: 34,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        padding: EdgeInsets.zero,
        color: const Color(0xFFE84F5F),
        tooltip: icon == Icons.add ? 'Add one' : 'Remove one',
      ),
    );
  }
}

class _CheckoutInfoCard extends StatelessWidget {
  const _CheckoutInfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E9EF)),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4EA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFFE84F5F)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF202124),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF737782)),
                ),
              ],
            ),
          ),
          TextButton(onPressed: () {}, child: Text(action)),
        ],
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({required this.controller});

  final CartController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E9EF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _SummaryRow(
            label: 'Subtotal',
            value: controller.money(controller.subtotal),
          ),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'VAT (10%)',
            value: controller.money(controller.vat),
          ),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Delivery',
            value: controller.money(controller.delivery),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFE8E9EF)),
          ),
          _SummaryRow(
            label: 'Total',
            value: controller.money(controller.total),
            isTotal: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: isTotal
                  ? const Color(0xFF202124)
                  : const Color(0xFF737782),
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? const Color(0xFFE84F5F) : const Color(0xFF202124),
            fontSize: isTotal ? 20 : 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _EmptyOrder extends StatelessWidget {
  const _EmptyOrder({required this.onBrowseBooks});

  final VoidCallback onBrowseBooks;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 34, 24, 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE8E9EF)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 76,
              width: 76,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4EA),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 38,
                color: Color(0xFFE84F5F),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Your order is empty',
              style: TextStyle(
                color: Color(0xFF202124),
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose books from the home page and they will appear here for checkout.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF737782),
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 48,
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
      ),
    );
  }
}

class _CheckoutReceiptDialog extends StatelessWidget {
  const _CheckoutReceiptDialog({
    required this.controller,
    required this.receipt,
  });

  final CartController controller;
  final OrderReceipt receipt;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 620),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 14),
              child: Column(
                children: [
                  Container(
                    height: 64,
                    width: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF8EF),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.receipt_long_rounded,
                      color: Color(0xFF22A65A),
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Receipt',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${receipt.totalItems} item(s) purchased',
                    style: const TextStyle(color: Color(0xFF737782)),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE8E9EF)),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
                children: [
                  const _ReceiptSectionTitle(title: 'Purchased books'),
                  const SizedBox(height: 8),
                  for (final item in receipt.items) ...[
                    _ReceiptItemRow(controller: controller, item: item),
                    const SizedBox(height: 10),
                  ],
                  const Divider(height: 24, color: Color(0xFFE8E9EF)),
                  _ReceiptTotalRow(
                    label: 'Subtotal',
                    value: controller.money(receipt.subtotal),
                  ),
                  const SizedBox(height: 9),
                  _ReceiptTotalRow(
                    label: 'VAT (10%)',
                    value: controller.money(receipt.vat),
                  ),
                  const SizedBox(height: 9),
                  _ReceiptTotalRow(
                    label: 'Delivery',
                    value: controller.money(receipt.delivery),
                  ),
                  const Divider(height: 24, color: Color(0xFFE8E9EF)),
                  _ReceiptTotalRow(
                    label: 'Total price',
                    value: controller.money(receipt.total),
                    isTotal: true,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: Get.back,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE84F5F),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptSectionTitle extends StatelessWidget {
  const _ReceiptSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF202124),
        fontSize: 15,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _ReceiptItemRow extends StatelessWidget {
  const _ReceiptItemRow({required this.controller, required this.item});

  final CartController controller;
  final OrderReceiptItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 54,
            width: 38,
            child: Image.network(
              item.book.coverUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return DecoratedBox(
                  decoration: BoxDecoration(color: item.book.accentColor),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF202124),
                  fontWeight: FontWeight.w900,
                  height: 1.18,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${item.book.code}  x${item.quantity}  @ ${controller.money(item.unitPrice)}',
                style: const TextStyle(color: Color(0xFF737782), fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          controller.money(item.lineTotal),
          style: const TextStyle(
            color: Color(0xFFE84F5F),
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _ReceiptTotalRow extends StatelessWidget {
  const _ReceiptTotalRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: isTotal
                  ? const Color(0xFF202124)
                  : const Color(0xFF737782),
              fontSize: isTotal ? 17 : 14,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? const Color(0xFFE84F5F) : const Color(0xFF202124),
            fontSize: isTotal ? 19 : 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
