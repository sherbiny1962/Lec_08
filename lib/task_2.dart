void main() {
  final library = Library('head quarter library');

  // add books
  library.addBook(
    Book(isbn: '101', title: 'learning Dart', author: 'Lamia Moatasem'),
  );
  library.addBook(
    Book(isbn: '102', title: 'practicing Dart', author: 'Mohsen Amer'),
  );

  // add members
  library.registerMember(Member(id: 'M1', name: 'Ekrami'));
  library.registerMember(Member(id: 'M2', name: 'Atef'));

  library.displayInventory();

  // borrowing
  library.borrowBook('M1', '101');
  library.borrowBook('M2', '101');
  library.borrowBook('M2', '102');

  library.displayInventory();

  // returning
  library.returnBook('M1', '101');
  library.borrowBook('M2', '101');

  library.displayInventory();
}

// ===========================================================================
class Book {
  final String isbn;
  final String title;
  final String author;
  bool _isAvailable = true;

  Book({required this.isbn, required this.title, required this.author});

  bool get isAvailable => _isAvailable;

  void borrow() => _isAvailable = false;
  void returnBook() => _isAvailable = true;

  @override
  String toString() =>
      '"$title" by $author [${_isAvailable ? 'available' : 'borrowed'}]';
}
// ===========================================================================

class Member {
  final String id;
  final String name;
  final List<Book> _borrowedBooks = [];

  Member({required this.id, required this.name});

  List<Book> get borrowedBooks => List.unmodifiable(_borrowedBooks);

  void addBook(Book book) => _borrowedBooks.add(book);
  void removeBook(Book book) => _borrowedBooks.remove(book);

  @override
  String toString() => '$name (Id: $id) - borrowed: ${_borrowedBooks.length}';
}
// ===========================================================================

class Library {
  final String name;
  final List<Book> _books = [];
  final List<Member> _members = [];

  Library(this.name);

  void addBook(Book book) {
    _books.add(book);
    print('added: ${book.title}');
  }

  void registerMember(Member member) {
    _members.add(member);
    print('registered: ${member.name}');
  }

  void borrowBook(String memberId, String isbn) {
    final member = _findMember(memberId);
    final book = _findBook(isbn);

    if (member == null) {
      print('error: member $memberId not found.');
      return;
    }
    if (book == null) {
      print('error: book with ISBN $isbn not found.');
      return;
    }
    if (!book.isAvailable) {
      print('sorry, "${book.title}" is already borrowed.');
      return;
    }

    book.borrow();
    member.addBook(book);
    print('success: ${member.name} borrowed "${book.title}".');
  }

  void returnBook(String memberId, String isbn) {
    final member = _findMember(memberId);
    final book = _findBook(isbn);

    if (member == null || book == null) {
      print('error: invalid member ID or book ISBN.');
      return;
    }

    if (!member.borrowedBooks.contains(book)) {
      print('error: ${member.name} does not have "${book.title}".');
      return;
    }

    book.returnBook();
    member.removeBook(book);
    print('success: ${member.name} returned "${book.title}".');
  }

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
    print('\n--- $name stock ---');
    for (var book in _books) {
      print(book);
    }
    print('-------------------------\n');
  }
}
// ===========================================================================