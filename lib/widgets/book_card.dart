import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/data/book_data.dart';
import 'package:mad/screen/book_detail_screen.dart';

class BookCard extends StatelessWidget {
  const BookCard({
    super.key,
    required this.book,
    this.compact = false,
    this.showAuthor = false,
    this.enableTap = true,
  });

  final BookItem book;
  final bool compact;
  final bool showAuthor;
  final bool enableTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enableTap
          ? () {
              Get.to(() => BookDetailScreen(book: book));
            }
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: compact ? 0.72 : 0.68,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 18,
                    offset: Offset(0, 9),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  book.coverUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _CoverFallback(book: book);
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    }
                    return _CoverFallback(book: book, isLoading: true);
                  },
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 8 : 12),
          Text(
            book.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Color(0xFF333333),
              fontSize: compact ? 13 : 16,
              fontWeight: FontWeight.w500,
              height: compact ? 1.1 : 1.2,
            ),
          ),
          if (showAuthor) ...[
            SizedBox(height: compact ? 1 : 2),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Color(0xFF9B9B9B),
                fontSize: compact ? 11 : 12,
                height: 1.1,
              ),
            ),
          ],
          SizedBox(height: compact ? 5 : 7),
          Text(
            book.code,
            style: TextStyle(
              color: Color(0xFFAAAAAA),
              fontSize: compact ? 11 : 13,
            ),
          ),
        ],
      ),
    );
  }
}

class HorizontalBookTile extends StatelessWidget {
  const HorizontalBookTile({super.key, required this.book});

  final BookItem book;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Get.to(() => BookDetailScreen(book: book));
      },
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Color(0xFFF0F0F0)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 66,
              child: BookCard(book: book, compact: true, enableTap: false),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 6),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Color(0xFF9A9A9A)),
                  ),
                  SizedBox(height: 10),
                  Text(
                    book.code,
                    style: TextStyle(
                      color: Color(0xFFE84F5F),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Color(0xFFBBBBBB)),
          ],
        ),
      ),
    );
  }
}

class _CoverFallback extends StatelessWidget {
  const _CoverFallback({required this.book, this.isLoading = false});

  final BookItem book;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            book.accentColor,
            Color.lerp(book.accentColor, Colors.black, 0.34)!,
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isLoading ? Icons.cloud_download_outlined : Icons.menu_book,
              color: Colors.white,
              size: 28,
            ),
            Spacer(),
            Text(
              book.title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1.12,
              ),
            ),
            SizedBox(height: 8),
            Text(book.code, style: TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}
