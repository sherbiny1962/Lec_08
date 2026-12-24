class Book {
  final String isbn;
  final String title;
  final String author;
  bool _isAvailable = true;

  Book({
    required this.isbn,
    required this.title,
    required this.author,
  });

  // Getter to safely read availability without allowing direct external changes
  bool get isAvailable => _isAvailable;

  void borrow() => _isAvailable = false;
  void returnBook() => _isAvailable = true;

  @override
  String toString() =>
      '"$title" by $author [${_isAvailable ? 'Available' : 'Borrowed'}]';
}
// -----------------------------------------------------------------------------

class Member {
  final String id;
  final String name;
  final List<Book> _borrowedBooks = [];

  Member({required this.id, required this.name});

  // Return an unmodifiable view so outside code can't bypass library rules
  List<Book> get borrowedBooks => List.unmodifiable(_borrowedBooks);

  void addBook(Book book) => _borrowedBooks.add(book);
  void removeBook(Book book) => _borrowedBooks.remove(book);

  @override
  String toString() => '$name (ID: $id) - Borrowed: ${_borrowedBooks.length}';
}
// -----------------------------------------------------------------------------

class Library {
  final String name;
  final List<Book> _books = [];
  final List<Member> _members = [];

  Library(this.name);

  void addBook(Book book) {
    _books.add(book);
    print('Added: ${book.title}');
  }

  void registerMember(Member member) {
    _members.add(member);
    print('Registered: ${member.name}');
  }

  void borrowBook(String memberId, String isbn) {
    final member = _findMember(memberId);
    final book = _findBook(isbn);

    if (member == null) {
      print('Error: Member $memberId not found.');
      return;
    }
    if (book == null) {
      print('Error: Book with ISBN $isbn not found.');
      return;
    }
    if (!book.isAvailable) {
      print('Sorry, "${book.title}" is already borrowed.');
      return;
    }

    book.borrow();
    member.addBook(book);
    print('Success: ${member.name} borrowed "${book.title}".');
  }

  void returnBook(String memberId, String isbn) {
    final member = _findMember(memberId);
    final book = _findBook(isbn);

    if (member == null || book == null) {
      print('Error: Invalid member ID or book ISBN.');
      return;
    }

    if (!member.borrowedBooks.contains(book)) {
      print('Error: ${member.name} does not have "${book.title}".');
      return;
    }

    book.returnBook();
    member.removeBook(book);
    print('Success: ${member.name} returned "${book.title}".');
  }

  // Helper methods using null-safe search
  Member? _findMember(String id) {
    for (var member in _members) {
      if (member.id == id) return member;
    }
    return null;
  }

  Book? _findBook(String isbn) {
    for (var book in _books) {
      if (book.isbn == isbn) return book;
    }
    return null;
  }

  void displayInventory() {
    print('\n--- $name Inventory ---');
    for (var book in _books) {
      print(book);
    }
    print('-------------------------\n');
  }
}
// -----------------------------------------------------------------------------
void main() {
  final library = Library('City Central Library');

  // 1. Add Books
  library.addBook(Book(isbn: '101', title: 'Clean Code', author: 'Robert Martin'));
  library.addBook(Book(isbn: '102', title: 'Dart Apprentice', author: 'Jonathan Sande'));

  // 2. Register Members
  library.registerMember(Member(id: 'M1', name: 'Alice'));
  library.registerMember(Member(id: 'M2', name: 'Bob'));

  library.displayInventory();

  // 3. Borrowing Operations
  library.borrowBook('M1', '101'); // Alice borrows Clean Code
  library.borrowBook('M2', '101'); // Fails: Already borrowed
  library.borrowBook('M2', '102'); // Bob borrows Dart Apprentice

  library.displayInventory();

  // 4. Returning Operations
  library.returnBook('M1', '101'); // Alice returns Clean Code
  library.borrowBook('M2', '101'); // Now Bob can borrow it

  library.displayInventory();
}