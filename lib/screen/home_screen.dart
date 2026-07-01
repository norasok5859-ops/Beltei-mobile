import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/controllers/home_controller.dart';
import 'package:mad/data/book_data.dart';
import 'package:mad/widgets/book_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());

    return Obx(() {
      final filteredBooks = controller.filteredBooks;
      // ignore: no_leading_underscores_for_local_identifiers
      final _displayName = controller.displayName.value;
      final selectedCategory = controller.selectedCategory.value;

      return Scaffold(
        backgroundColor: const Color(0xFFFBFBFC),
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _TopBar(),
                      const SizedBox(height: 24),
                      Text(
                        'សួស្តី, $_displayName',
                        style: const TextStyle(
                          color: Color(0xFFE84F5F),
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'ថ្ងៃនេះអ្នកចង់អានសៀវភៅអ្វី?',
                        style: TextStyle(
                          color: Color(0xFF555555),
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _SearchBar(onChanged: controller.updateSearch),
                      const SizedBox(height: 18),
                      _CategoryTabs(
                        selectedCategory: selectedCategory,
                        onSelected: controller.selectCategory,
                      ),
                      const SizedBox(height: 22),
                      _StoreBanner(book: popularBooks.first),
                      const SizedBox(height: 24),
                      const _SectionHeader(
                        title: 'សៀវភៅកំពុងពេញនិយម',
                        action: 'អូសមើល',
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _SwipeBookRow(books: featuredBooks)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
                  child: _SectionHeader(
                    title: selectedCategory == categoryAll
                        ? 'សៀវភៅទាំងអស់'
                        : selectedCategory,
                    action: '${filteredBooks.length} ក្បាល',
                  ),
                ),
              ),
              if (filteredBooks.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyBooks(),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return BookCard(
                        book: filteredBooks[index],
                        showAuthor: true,
                      );
                    }, childCount: filteredBooks.length),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 18,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.44,
                        ),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.menu_rounded),
          iconSize: 32,
          color: const Color(0xFF333333),
          tooltip: 'ម៉ឺនុយ',
        ),
        const Spacer(),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none_rounded),
          iconSize: 30,
          color: const Color(0xFF333333),
          tooltip: 'ការជូនដំណឹង',
        ),
        const SizedBox(width: 6),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.account_circle_outlined),
          iconSize: 36,
          color: Color(0xFF777777),
          tooltip: 'គណនី',
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE3E3E7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Color(0xFF777777), size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'ស្វែងរក...',
                hintStyle: TextStyle(color: Color(0xFF8E8E93), fontSize: 18),
              ),
              style: const TextStyle(fontSize: 17),
            ),
          ),
          const Icon(Icons.mic_none, color: Color(0xFF777777), size: 26),
          Container(
            height: 36,
            width: 1,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            color: const Color(0xFFE7E7E7),
          ),
          const Icon(Icons.tune, color: Color(0xFFE84F5F), size: 28),
        ],
      ),
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs({
    required this.selectedCategory,
    required this.onSelected,
  });

  final String selectedCategory;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: bookCategories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 18),
        itemBuilder: (context, index) {
          final category = bookCategories[index];
          final isSelected = category == selectedCategory;

          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => onSelected(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFE84F5F).withValues(alpha: 0.10)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                category,
                style: TextStyle(
                  color: isSelected
                      ? const Color(0xFFE84F5F)
                      : const Color(0xFF9A9A9A),
                  fontSize: 18,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StoreBanner extends StatelessWidget {
  const _StoreBanner({required this.book});

  final BookItem book;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 126,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF222222),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'សៀវភៅណែនាំ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'ពេញនិយម៖ ${book.title}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const Spacer(),
                const Text(
                  'ជ្រើសរើសសម្រាប់អ្នកអានខ្មែរ',
                  style: TextStyle(color: Color(0xFFFFD166), fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 72,
              height: 100,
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
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.action});

  final String title;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          action,
          style: const TextStyle(
            color: Color(0xFFE84F5F),
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _SwipeBookRow extends StatelessWidget {
  const _SwipeBookRow({required this.books});

  final List<BookItem> books;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 244,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: books.length,
        separatorBuilder: (context, index) => const SizedBox(width: 18),
        itemBuilder: (context, index) {
          return SizedBox(
            width: 110,
            child: BookCard(
              book: books[index],
              compact: true,
              showAuthor: true,
            ),
          );
        },
      ),
    );
  }
}

class _EmptyBooks extends StatelessWidget {
  const _EmptyBooks();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 44, color: Color(0xFFB0B0B0)),
            SizedBox(height: 12),
            Text(
              'រកមិនឃើញសៀវភៅ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 6),
            Text(
              'សូមសាកល្បងពាក្យស្វែងរក ឬប្រភេទផ្សេងទៀត។',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF777777)),
            ),
          ],
        ),
      ),
    );
  }
}
