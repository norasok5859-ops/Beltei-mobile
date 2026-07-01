import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/data/book_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrderReceiptItem {
  const OrderReceiptItem({
    required this.book,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  final BookItem book;
  final int quantity;
  final double unitPrice;
  final double lineTotal;
}

class OrderReceipt {
  const OrderReceipt({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.vat,
    required this.delivery,
    required this.total,
    required this.createdAt,
  });

  final String id;
  final List<OrderReceiptItem> items;
  final double subtotal;
  final double vat;
  final double delivery;
  final double total;
  final DateTime createdAt;

  int get totalItems {
    return items.fold(0, (total, item) => total + item.quantity);
  }
}

class CartController extends GetxController {
  static const double vatRate = 0.10;
  static const double deliveryFee = 1.50;
  static const String _historyKey = 'orderReceiptHistory';

  final quantities = <String, int>{}.obs;
  final isCheckingOut = false.obs;
  final receiptHistory = <OrderReceipt>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadReceiptHistory();
  }

  List<BookItem> get cartBooks {
    return allBooks.where((book) => quantities.containsKey(book.code)).toList();
  }

  int get totalItems {
    return quantities.values.fold(0, (total, quantity) => total + quantity);
  }

  double get subtotal {
    return cartBooks.fold(0, (total, book) {
      final quantity = quantities[book.code] ?? 0;
      return total + book.price * quantity;
    });
  }

  double get vat {
    return subtotal * vatRate;
  }

  double get delivery {
    return quantities.isEmpty ? 0 : deliveryFee;
  }

  double get total {
    return subtotal + vat + delivery;
  }

  String money(double value) {
    return '\$${value.toStringAsFixed(2)}';
  }

  void addBook(BookItem book) {
    quantities[book.code] = (quantities[book.code] ?? 0) + 1;
  }

  void addReceiptToCart(OrderReceipt receipt) {
    quantities.clear();
    for (final item in receipt.items) {
      quantities[item.book.code] = item.quantity;
    }

    Get.rawSnackbar(
      titleText: const Text(
        'Order loaded',
        style: TextStyle(color: Color(0xFF202124), fontWeight: FontWeight.w900),
      ),
      messageText: const Text(
        'The old receipt items replaced your current cart.',
        style: TextStyle(color: Color(0xFF333333)),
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

  void changeQuantity(BookItem book, int delta) {
    final next = (quantities[book.code] ?? 0) + delta;
    if (next <= 0) {
      quantities.remove(book.code);
    } else {
      quantities[book.code] = next;
    }
  }

  Future<OrderReceipt?> checkout() async {
    if (quantities.isEmpty || isCheckingOut.value) {
      return null;
    }

    isCheckingOut.value = true;
    await Future<void>.delayed(const Duration(milliseconds: 650));
    final createdAt = DateTime.now();
    final receipt = OrderReceipt(
      id: createdAt.microsecondsSinceEpoch.toString(),
      items: cartBooks.map((book) {
        final quantity = quantities[book.code] ?? 0;
        return OrderReceiptItem(
          book: book,
          quantity: quantity,
          unitPrice: book.price,
          lineTotal: book.price * quantity,
        );
      }).toList(),
      subtotal: subtotal,
      vat: vat,
      delivery: delivery,
      total: total,
      createdAt: createdAt,
    );
    receiptHistory.insert(0, receipt);
    await _saveReceiptHistory();
    quantities.clear();
    isCheckingOut.value = false;
    return receipt;
  }

  Future<void> loadReceiptHistory() async {
    final pref = await SharedPreferences.getInstance();
    final rawHistory = pref.getString(_historyKey);
    if (rawHistory == null || rawHistory.isEmpty) {
      return;
    }

    final decoded = jsonDecode(rawHistory) as List<dynamic>;
    receiptHistory.assignAll(decoded.map(_receiptFromJson));
  }

  Future<void> _saveReceiptHistory() async {
    final pref = await SharedPreferences.getInstance();
    final encoded = jsonEncode(receiptHistory.map(_receiptToJson).toList());
    await pref.setString(_historyKey, encoded);
  }

  Map<String, Object?> _receiptToJson(OrderReceipt receipt) {
    return {
      'id': receipt.id,
      'createdAt': receipt.createdAt.toIso8601String(),
      'subtotal': receipt.subtotal,
      'vat': receipt.vat,
      'delivery': receipt.delivery,
      'total': receipt.total,
      'items': receipt.items.map((item) {
        return {
          'bookCode': item.book.code,
          'quantity': item.quantity,
          'unitPrice': item.unitPrice,
          'lineTotal': item.lineTotal,
        };
      }).toList(),
    };
  }

  OrderReceipt _receiptFromJson(dynamic value) {
    final map = value as Map<String, dynamic>;
    final items = (map['items'] as List<dynamic>).map((itemValue) {
      final itemMap = itemValue as Map<String, dynamic>;
      final code = itemMap['bookCode'] as String;
      final book = allBooks.firstWhere(
        (book) => book.code == code,
        orElse: () => allBooks.first,
      );
      final quantity = (itemMap['quantity'] as num).toInt();
      final unitPrice = (itemMap['unitPrice'] as num).toDouble();
      return OrderReceiptItem(
        book: book,
        quantity: quantity,
        unitPrice: unitPrice,
        lineTotal:
            (itemMap['lineTotal'] as num?)?.toDouble() ?? unitPrice * quantity,
      );
    }).toList();

    return OrderReceipt(
      id: map['id'] as String,
      items: items,
      subtotal: (map['subtotal'] as num).toDouble(),
      vat: (map['vat'] as num).toDouble(),
      delivery: (map['delivery'] as num).toDouble(),
      total: (map['total'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
