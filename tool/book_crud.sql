-- Open mad_books.db in VS Code SQLite Explorer or DB Browser for SQLite.
-- Run only the statement you need.

CREATE TABLE IF NOT EXISTS books (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  author TEXT NOT NULL,
  code TEXT NOT NULL,
  price REAL NOT NULL,
  createdAt TEXT NOT NULL
);

-- View all books, newest first
SELECT id, title, author, code, price, createdAt
FROM books
ORDER BY id DESC;

-- View all books sorted by created date, newest first
SELECT id, title, author, code, price, createdAt
FROM books
ORDER BY createdAt DESC;

-- View all books sorted by created date, oldest first
SELECT id, title, author, code, price, createdAt
FROM books
ORDER BY createdAt ASC;

-- Add data
INSERT INTO books (title, author, code, price, createdAt)
VALUES ('New Book Title', 'Author Name', 'B003', 15.00, datetime('now'));

-- Update data by id
UPDATE books
SET
  title = 'Updated Book Title',
  author = 'Updated Author',
  code = 'B003',
  price = 18.50
WHERE id = 1;

-- Delete data by id
DELETE FROM books
WHERE id = 1;

-- Delete all data from books
DELETE FROM books;
