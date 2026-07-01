import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/models/book_record.dart';
import 'package:mad/services/book_database.dart';
import 'package:mad/services/database_config.dart';

class BookCrudScreen extends StatefulWidget {
  const BookCrudScreen({super.key});

  @override
  State<BookCrudScreen> createState() => _BookCrudScreenState();
}

class _BookCrudScreenState extends State<BookCrudScreen> {
  late Future<List<BookRecord>> _booksFuture;

  @override
  void initState() {
    super.initState();
    _refreshBooks();
  }

  void _refreshBooks() {
    if (!supportsBookDatabase) {
      _booksFuture = Future.error(databaseUnavailableMessage);
      return;
    }

    _booksFuture = BookDatabase.instance.getBooks();
  }

  Future<void> _openBookForm([BookRecord? book]) async {
    final result = await Get.bottomSheet<bool>(
      _BookFormSheet(book: book),
      isScrollControlled: true,
      ignoreSafeArea: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );

    if (result == true && mounted) {
      setState(_refreshBooks);
    }
  }

  Future<void> _deleteBook(BookRecord book) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete book?'),
        content: Text('Delete "${book.title}" from SQLite?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || book.id == null) {
      return;
    }

    await BookDatabase.instance.deleteBook(book.id!);
    if (!mounted) {
      return;
    }
    setState(_refreshBooks);
    Get.snackbar('Deleted', 'Book deleted');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FutureBuilder<List<BookRecord>>(
          future: _booksFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _ErrorState(
                message: snapshot.error.toString(),
                onRetry: () => setState(_refreshBooks),
              );
            }

            final books = snapshot.data ?? [];

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 96),
              itemCount: books.length + 1,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const _Header();
                }

                final book = books[index - 1];
                return _BookCrudTile(
                  book: book,
                  onEdit: () => _openBookForm(book),
                  onDelete: () => _deleteBook(book),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openBookForm(),
        backgroundColor: const Color(0xFFE84F5F),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Book'),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SQLite Book CRUD',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: 8),
          Text(
            'Create, read, update, and delete books using sqflite.',
            style: TextStyle(color: Color(0xFF777777), fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _BookCrudTile extends StatelessWidget {
  const _BookCrudTile({
    required this.book,
    required this.onEdit,
    required this.onDelete,
  });

  final BookRecord book;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFE84F5F).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.menu_book, color: Color(0xFFE84F5F)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${book.author} | ${book.code}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF777777)),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${book.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color(0xFFE84F5F),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: onDelete,
            color: Colors.red,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class _BookFormSheet extends StatefulWidget {
  const _BookFormSheet({this.book});

  final BookRecord? book;

  @override
  State<_BookFormSheet> createState() => _BookFormSheetState();
}

class _BookFormSheetState extends State<_BookFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _codeController;
  late final TextEditingController _priceController;
  bool _isSaving = false;

  bool get _isEditing => widget.book != null;

  @override
  void initState() {
    super.initState();
    final book = widget.book;
    _titleController = TextEditingController(text: book?.title ?? '');
    _authorController = TextEditingController(text: book?.author ?? '');
    _codeController = TextEditingController(text: book?.code ?? '');
    _priceController = TextEditingController(
      text: book == null ? '' : book.price.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _codeController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final price = double.parse(_priceController.text.trim());
    final book = BookRecord(
      id: widget.book?.id,
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      code: _codeController.text.trim(),
      price: price,
      createdAt: widget.book?.createdAt ?? DateTime.now(),
    );

    if (_isEditing) {
      await BookDatabase.instance.updateBook(book);
    } else {
      await BookDatabase.instance.addBook(book);
    }

    if (!mounted) {
      return;
    }
    Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing ? 'Edit Book' : 'Add Book',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 18),
              _CrudTextField(
                controller: _titleController,
                label: 'Title',
                icon: Icons.title,
              ),
              _CrudTextField(
                controller: _authorController,
                label: 'Author',
                icon: Icons.person_outline,
              ),
              _CrudTextField(
                controller: _codeController,
                label: 'Code',
                icon: Icons.qr_code_2,
              ),
              _CrudTextField(
                controller: _priceController,
                label: 'Price',
                icon: Icons.attach_money,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  final price = double.tryParse(text);
                  if (price == null || price < 0) {
                    return 'Please enter a valid price.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveBook,
                  icon: _isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isEditing ? 'Update Book' : 'Save Book'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE84F5F),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CrudTextField extends StatelessWidget {
  const _CrudTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator:
            validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return '$label could not be blank.';
              }
              return null;
            },
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 44),
            const SizedBox(height: 12),
            const Text(
              'Could not open SQLite database.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF777777)),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
