import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/controllers/cart_controller.dart';
import 'package:mad/controllers/main_controller.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  CartController get controller {
    if (Get.isRegistered<CartController>()) {
      return Get.find<CartController>();
    }
    return Get.put(CartController(), permanent: true);
  }

  void _orderAgain(OrderReceipt receipt, CartController controller) {
    controller.addReceiptToCart(receipt);
    if (Get.isBottomSheetOpen == true) {
      Get.back();
    }
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().changeTab(2);
    }
    Get.back();
  }

  void _showReceipt(OrderReceipt receipt, CartController controller) {
    Get.bottomSheet(
      _ReceiptDetailSheet(
        controller: controller,
        receipt: receipt,
        onOrderAgain: () => _orderAgain(receipt, controller),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartController = controller;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: Obx(() {
          final receipts = cartController.receiptHistory.toList();

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
            itemCount: receipts.isEmpty ? 2 : receipts.length + 1,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return const _HistoryHeader();
              }

              if (receipts.isEmpty) {
                return const _EmptyHistory();
              }

              final receipt = receipts[index - 1];
              return _ReceiptHistoryCard(
                receipt: receipt,
                controller: cartController,
                onView: () => _showReceipt(receipt, cartController),
                onOrderAgain: () => _orderAgain(receipt, cartController),
              );
            },
          );
        }),
      ),
    );
  }
}

class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
        ),
        const SizedBox(width: 4),
        const Expanded(
          child: Text(
            'Order history',
            style: TextStyle(
              color: Color(0xFF202124),
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReceiptHistoryCard extends StatelessWidget {
  const _ReceiptHistoryCard({
    required this.receipt,
    required this.controller,
    required this.onView,
    required this.onOrderAgain,
  });

  final OrderReceipt receipt;
  final CartController controller;
  final VoidCallback onView;
  final VoidCallback onOrderAgain;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E9EF)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF8EF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: Color(0xFF22A65A),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Receipt #${receipt.id.substring(receipt.id.length - 6)}',
                      style: const TextStyle(
                        color: Color(0xFF202124),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${receipt.totalItems} item(s) - ${_formatDate(receipt.createdAt)}',
                      style: const TextStyle(color: Color(0xFF737782)),
                    ),
                  ],
                ),
              ),
              Text(
                controller.money(receipt.total),
                style: const TextStyle(
                  color: Color(0xFFE84F5F),
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onView,
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('View receipt'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onOrderAgain,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE84F5F),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: const Text('Order again'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReceiptDetailSheet extends StatelessWidget {
  const _ReceiptDetailSheet({
    required this.controller,
    required this.receipt,
    required this.onOrderAgain,
  });

  final CartController controller;
  final OrderReceipt receipt;
  final VoidCallback onOrderAgain;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.82,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        builder: (context, scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Receipt detail',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: Get.back,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Text(
                'Receipt #${receipt.id.substring(receipt.id.length - 6)} - ${_formatDate(receipt.createdAt)}',
                style: const TextStyle(color: Color(0xFF737782)),
              ),
              const SizedBox(height: 18),
              const _ReceiptSectionTitle(title: 'Purchased books'),
              const SizedBox(height: 10),
              for (final item in receipt.items) ...[
                _ReceiptItemRow(controller: controller, item: item),
                const SizedBox(height: 12),
              ],
              const Divider(height: 28, color: Color(0xFFE8E9EF)),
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
              const Divider(height: 28, color: Color(0xFFE8E9EF)),
              _ReceiptTotalRow(
                label: 'Total price',
                value: controller.money(receipt.total),
                isTotal: true,
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: onOrderAgain,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE84F5F),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: const Text(
                    'Order again',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          );
        },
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
        fontSize: 16,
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

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 80),
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8E9EF)),
      ),
      child: const Column(
        children: [
          Icon(Icons.receipt_long_outlined, color: Color(0xFFE84F5F), size: 48),
          SizedBox(height: 14),
          Text(
            'No receipts yet',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: 6),
          Text(
            'Completed checkouts will appear here for user or admin review.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF737782), height: 1.4),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime dateTime) {
  final month = dateTime.month.toString().padLeft(2, '0');
  final day = dateTime.day.toString().padLeft(2, '0');
  final hour = dateTime.hour.toString().padLeft(2, '0');
  final minute = dateTime.minute.toString().padLeft(2, '0');
  return '${dateTime.year}-$month-$day $hour:$minute';
}
