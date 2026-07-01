import 'package:flutter/material.dart';

class BookItem {
  const BookItem({
    required this.code,
    required this.title,
    required this.coverUrl,
    required this.accentColor,
    required this.category,
    required this.author,
    required this.rating,
    required this.description,
  });

  final String code;
  final String title;
  final String coverUrl;
  final Color accentColor;
  final String category;
  final String author;
  final double rating;
  final String description;

  double get price {
    final number = int.tryParse(code.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
    return 7.5 + (number % 8) * 1.25;
  }
}

const String categoryAll = 'ទាំងអស់';
const String categoryPopular = 'ពេញនិយម';
const String categoryScience = 'វិទ្យាសាស្រ្ត';
const String categoryBusiness = 'អាជីវកម្ម';
const String categoryPolitics = 'នយោបាយ';
const String categoryTechnology = 'បច្ចេកវិទ្យា';

const List<String> bookCategories = [
  categoryAll,
  categoryPopular,
  categoryScience,
  categoryBusiness,
  categoryPolitics,
  categoryTechnology,
];

const List<BookItem> allBooks = [
  BookItem(
    code: 'B001',
    title: 'ការចាប់ផ្តើមអាជីវកម្មឆ្លាតវៃ',
    author: 'អេរិក រីស',
    category: categoryBusiness,
    rating: 4.8,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780307887894-L.jpg',
    accentColor: Color(0xFFF15A24),
    description:
        'សៀវភៅនេះបង្ហាញពីវិធីបង្កើតផលិតផល និងសាកល្បងគំនិតអាជីវកម្មឱ្យបានលឿន។ វាសមស្របសម្រាប់អ្នកចង់ចាប់ផ្តើមអាជីវកម្ម ឬអភិវឌ្ឍគម្រោងថ្មីៗដោយកាត់បន្ថយការខាតបង់។',
  ),
  BookItem(
    code: 'B002',
    title: 'ទម្លាប់៧យ៉ាងរបស់មនុស្សមានប្រសិទ្ធភាព',
    author: 'ស្ទីវិន កូវី',
    category: categoryPopular,
    rating: 4.7,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780743269513-L.jpg',
    accentColor: Color(0xFFB65A2A),
    description:
        'សៀវភៅអភិវឌ្ឍខ្លួនដ៏ល្បីមួយ ដែលណែនាំអំពីវិន័យ ការគ្រប់គ្រងពេលវេលា ការដឹកនាំ និងការបង្កើតទម្លាប់ល្អសម្រាប់ជីវិតប្រចាំថ្ងៃ។',
  ),
  BookItem(
    code: 'B003',
    title: 'ច្បាប់ សាសនា និងសង្គម',
    author: 'ម៉ាស៊ី ហាមីលតុន',
    category: categoryPolitics,
    rating: 4.3,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780521853040-L.jpg',
    accentColor: Color(0xFF171717),
    description:
        'សៀវភៅនេះពិភាក្សាអំពីទំនាក់ទំនងរវាងច្បាប់ សាសនា និងសង្គម។ វាជួយឱ្យអ្នកអានយល់ពីការទទួលខុសត្រូវសាធារណៈ និងការសម្រេចចិត្តក្នុងប្រព័ន្ធច្បាប់។',
  ),
  BookItem(
    code: 'B004',
    title: 'រៀនភាសា Dart សម្រាប់អ្នកចាប់ផ្តើម',
    author: 'ចូណាថាន សាន់ដេ',
    category: categoryTechnology,
    rating: 4.5,
    coverUrl: 'https://pictures.abebooks.com/isbn/9781950325788-us.jpg',
    accentColor: Color(0xFF6BCAE8),
    description:
        'សៀវភៅណែនាំមូលដ្ឋានភាសា Dart សម្រាប់អ្នកចង់បង្កើតកម្មវិធី Flutter។ មានឧទាហរណ៍ងាយយល់ និងលំហាត់សម្រាប់អនុវត្ត។',
  ),
  BookItem(
    code: 'B005',
    title: 'រូបមន្ត Flutter សម្រាប់អភិវឌ្ឍកម្មវិធី',
    author: 'ស៊ីម៉ូន អាឡេសាន់ឌ្រា',
    category: categoryTechnology,
    rating: 4.6,
    coverUrl: 'https://pictures.abebooks.com/isbn/9781803245430-us.jpg',
    accentColor: Color(0xFF1E70B7),
    description:
        'សៀវភៅនេះប្រមូលផ្តុំវិធីដោះស្រាយបញ្ហាជាក់ស្តែងក្នុង Flutter ដូចជា UI, state, navigation, data និងរចនាសម្ព័ន្ធកម្មវិធី។',
  ),
  BookItem(
    code: 'B006',
    title: 'រៀន Java Programming',
    author: 'ប្រេត ស្ពែល',
    category: categoryTechnology,
    rating: 4.2,
    coverUrl: 'https://pictures.abebooks.com/isbn/9781430212355-us.jpg',
    accentColor: Color(0xFFFBC02D),
    description:
        'សៀវភៅបង្រៀនគោលគំនិតសំខាន់ៗនៃភាសា Java រួមមាន class, object, control flow និងការសរសេរកម្មវិធីជាក់ស្តែង។',
  ),
  BookItem(
    code: 'B007',
    title: 'ប្រវត្តិសង្ខេបនៃពេលវេលា',
    author: 'ស្ទីវិន ហកគីង',
    category: categoryScience,
    rating: 4.8,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780553380163-L.jpg',
    accentColor: Color(0xFF263238),
    description:
        'សៀវភៅវិទ្យាសាស្រ្តដែលពន្យល់អំពីលំហ ពេលវេលា រន្ធខ្មៅ និងសកលលោកដោយភាសាដែលអ្នកអានទូទៅអាចយល់បាន។',
  ),
  BookItem(
    code: 'B008',
    title: 'ហ្សែន និងការវិវត្ត',
    author: 'រីឆាត ដកគីនស៍',
    category: categoryScience,
    rating: 4.4,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780199291151-L.jpg',
    accentColor: Color(0xFF00695C),
    description:
        'សៀវភៅពន្យល់អំពីការវិវត្តន៍តាមរយៈហ្សែន ឥរិយាបថ និងជម្រើសធម្មជាតិ។ វាសមស្របសម្រាប់អ្នកចូលចិត្តជីវវិទ្យា។',
  ),
  BookItem(
    code: 'B009',
    title: 'ដំណើរទៅកាន់សកលលោក',
    author: 'ខាល សេហ្គាន',
    category: categoryScience,
    rating: 4.9,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780345539434-L.jpg',
    accentColor: Color(0xFF3949AB),
    description:
        'សៀវភៅបែបវិទ្យាសាស្រ្តនិងទស្សនវិជ្ជា ដែលនាំអ្នកអានស្វែងយល់អំពីតារាសាស្រ្ត ប្រវត្តិវិទ្យាសាស្រ្ត និងទីតាំងរបស់មនុស្សក្នុងសកលលោក។',
  ),
  BookItem(
    code: 'B010',
    title: 'ពីល្អទៅអស្ចារ្យ',
    author: 'ជីម ខូលីនស៍',
    category: categoryBusiness,
    rating: 4.5,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780066620992-L.jpg',
    accentColor: Color(0xFF263238),
    description:
        'សៀវភៅអាជីវកម្មដែលបង្ហាញពីរបៀបក្រុមហ៊ុនធម្មតាអាចក្លាយជាក្រុមហ៊ុនខ្លាំងដោយវិន័យ ការដឹកនាំ និងការសម្រេចចិត្តត្រឹមត្រូវ។',
  ),
  BookItem(
    code: 'B011',
    title: 'ឪពុកអ្នកមាន ឪពុកអ្នកក្រ',
    author: 'រ៉ូបឺត គីយូសាគី',
    category: categoryBusiness,
    rating: 4.4,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9781612680194-L.jpg',
    accentColor: Color(0xFF7B1FA2),
    description:
        'សៀវភៅអប់រំហិរញ្ញវត្ថុផ្ទាល់ខ្លួន ដែលជួយអ្នកអានយល់អំពីទ្រព្យសកម្ម បំណុល ការវិនិយោគ និងទម្លាប់គិតអំពីលុយ។',
  ),
  BookItem(
    code: 'B012',
    title: 'អ្នកវិនិយោគឆ្លាតវៃ',
    author: 'បេនចាមីន ហ្គ្រាហាម',
    category: categoryBusiness,
    rating: 4.7,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780060555665-L.jpg',
    accentColor: Color(0xFF455A64),
    description:
        'សៀវភៅមូលដ្ឋានសម្រាប់ការវិនិយោគរយៈពេលវែង។ វាបង្រៀនអំពីការវិភាគតម្លៃ ភាពអត់ធ្មត់ និងការគ្រប់គ្រងហានិភ័យ។',
  ),
  BookItem(
    code: 'B013',
    title: 'មេដឹកនាំ និងអំណាច',
    author: 'នីកូឡូ ម៉ាគ្យាវេលី',
    category: categoryPolitics,
    rating: 4.1,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780140449150-L.jpg',
    accentColor: Color(0xFF8D6E63),
    description:
        'សៀវភៅនយោបាយបុរាណ ដែលពិភាក្សាអំពីអំណាច ការដឹកនាំ ការគ្រប់គ្រងរដ្ឋ និងការសម្រេចចិត្តពិបាកៗ។',
  ),
  BookItem(
    code: 'B014',
    title: 'នយោបាយ និងសង្គម',
    author: 'អារីស្តូត',
    category: categoryPolitics,
    rating: 4.0,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780140444216-L.jpg',
    accentColor: Color(0xFF607D8B),
    description:
        'សៀវភៅទស្សនវិជ្ជានយោបាយដែលនិយាយអំពីពលរដ្ឋ រដ្ឋាភិបាល សហគមន៍ និងគោលដៅនៃជីវិតល្អក្នុងសង្គម។',
  ),
  BookItem(
    code: 'B015',
    title: 'សរសេរកូដឱ្យស្អាត',
    author: 'រ៉ូបឺត ម៉ាទីន',
    category: categoryTechnology,
    rating: 4.8,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780132350884-L.jpg',
    accentColor: Color(0xFF0D47A1),
    description:
        'សៀវភៅសម្រាប់អ្នកសរសេរកម្មវិធី ដែលណែនាំអំពីរបៀបសរសេរកូដឱ្យងាយអាន ងាយថែទាំ និងមានគុណភាពវិជ្ជាជីវៈ។',
  ),
  BookItem(
    code: 'B016',
    title: 'គន្លឹះសាងសង់កម្មវិធី',
    author: 'ស្ទីវ ម៉ាក់ខនណែល',
    category: categoryTechnology,
    rating: 4.7,
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780735619678-L.jpg',
    accentColor: Color(0xFF546E7A),
    description:
        'សៀវភៅជ្រាលជ្រៅអំពីការរចនា ការសាកល្បង ការកែកំហុស និងការអនុវត្តវិជ្ជាជីវៈក្នុងការអភិវឌ្ឍកម្មវិធី។',
  ),
];

List<BookItem> get featuredBooks => allBooks.take(8).toList();

List<BookItem> get popularBooks =>
    allBooks.where((book) => book.rating >= 4.5).toList();

List<BookItem> booksByCategory(String category) {
  if (category == categoryAll) {
    return allBooks;
  }
  if (category == categoryPopular) {
    return popularBooks;
  }
  return allBooks.where((book) => book.category == category).toList();
}
