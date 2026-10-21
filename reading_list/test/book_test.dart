import 'package:flutter_test/flutter_test.dart';

import 'package:reading_list/models/book.dart';

void main() {
  test('totals over the seed', () {
    expect(totalPages(seed), 1220);
    expect(unread(seed).length, 4);
    expect(authors(seed).length, 5);
  });

  test('fromMap: missing year stays null and is not printed', () {
    final book = Book.fromMap({'title': 'X', 'author': 'Y', 'pages': 10});
    expect(book.year, isNull);
    expect(book.read, isFalse);
    expect(book.toString(), 'X — Y, 10 pp.');
  });

  test('toString prints the year when there is one', () {
    expect(
      seed[1].toString(),
      'Null Safety for Humans — B. Seitkali, 196 pp. (2022)',
    );
  });

  test('authors drops duplicates and keeps the order', () {
    final books = [
      Book(title: 'A', author: 'One', pages: 1),
      Book(title: 'B', author: 'Two', pages: 1),
      Book(title: 'C', author: 'One', pages: 1),
    ];
    expect(authors(books), ['One', 'Two']);
  });
}
