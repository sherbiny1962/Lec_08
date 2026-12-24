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
      '"$title" by $author [${_isAvailable ? 'Available' : 'Borrowed'}]';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Book && other.isbn == isbn);

  @override
  int get hashCode => isbn.hashCode;
}
// -----------------------------------------------------------------------------

class Member {
  final String id;
  final String name;

  Member({required this.id, required this.name});

  @override
  String toString() => '$name (ID: $id)';
}
// -----------------------------------------------------------------------------

class Borrow {
  final Book book;
  final Member member;
  final DateTime borrowDate;
  final DateTime dueDate;

  Borrow({
    required this.book,
    required this.member,
    required this.borrowDate,
    int loanDays = 14, // in days
  }) : dueDate = borrowDate.add(Duration(days: loanDays));

  // Checks if the book is overdue as of a given date (defaults to right now)
  bool isOverdue([DateTime? checkDate]) {
    final current = checkDate ?? DateTime.now();
    return current.isAfter(dueDate);
  }

  // Calculates how many full days past the due date the book is
  int daysOverdue([DateTime? checkDate]) {
    final current = checkDate ?? DateTime.now();
    if (!isOverdue(current)) return 0;
    return current.difference(dueDate).inDays;
  }

  // Calculates the total fine based on a daily rate
  double calculateFine({double dailyRate = 1.50, DateTime? returnDate}) {
    return daysOverdue(returnDate) * dailyRate;
  }
}
// -----------------------------------------------------------------------------

class Library {
  final String name;
  final double dailyFineRate;
  final List<Book> _books = [];
  final List<Member> _members = [];
  final List<Borrow> _activeLoans = [];

  Library(this.name, {this.dailyFineRate = 1.50});

  void addBook(Book book) {
    if (_books.contains(book)) return;
    _books.add(book);
  }

  void registerMember(Member member) => _members.add(member);

  // Added optional borrowDate parameter so you can easily test past dates
  void borrowBook(String memberId, String isbn, {DateTime? borrowDate, int loanDays = 14}) {
    final member = _findMember(memberId);
    final book = _findBook(isbn);

    if (member == null || book == null || !book.isAvailable) {
      print('Cannot complete loan for ISBN $isbn.');
      return;
    }

    book.borrow();
    final loan = Borrow(
      book: book,
      member: member,
      borrowDate: borrowDate ?? DateTime.now(),
      loanDays: loanDays,
    );
    _activeLoans.add(loan);

    print('${member.name} borrowed "${book.title}". Due on: ${_formatDate(loan.dueDate)}');
  }

  void returnBook(String memberId, String isbn, {DateTime? returnDate}) {
    final loan = _findActiveLoan(memberId, isbn);

    if (loan == null) {
      print('Error: No active loan found for member $memberId and book $isbn.');
      return;
    }

    final actualReturnDate = returnDate ?? DateTime.now();
    final fine = loan.calculateFine(
      dailyRate: dailyFineRate,
      returnDate: actualReturnDate,
    );

    loan.book.returnBook();
    _activeLoans.remove(loan);

    if (fine > 0) {
      final daysLate = loan.daysOverdue(actualReturnDate);
      print(
        'Returned "${loan.book.title}" LATE by $daysLate days. '
        'Fine due: \$${fine.toStringAsFixed(2)}',
      );
    } else {
      print('Returned "${loan.book.title}" on time. No fine.');
    }
  }

  void displayOverdueBooks([DateTime? asOfDate]) {
    final checkDate = asOfDate ?? DateTime.now();
    print('\n--- Overdue Books Report (${_formatDate(checkDate)}) ---');

    final overdueLoans = _activeLoans.where((loan) => loan.isOverdue(checkDate));

    if (overdueLoans.isEmpty) {
      print('No overdue books.');
    } else {
      for (var loan in overdueLoans) {
        final days = loan.daysOverdue(checkDate);
        final fine = loan.calculateFine(dailyRate: dailyFineRate, returnDate: checkDate);
        print(
          '• "${loan.book.title}" held by ${loan.member.name} '
          '($days days overdue | Accrued Fine: \$${fine.toStringAsFixed(2)})',
        );
      }
    }
    print('-------------------------------------------\n');
  }

  Member? _findMember(String id) {
    for (var m in _members) {
      if (m.id == id) return m;
    }
    return null;
  }

  Book? _findBook(String isbn) {
    for (var b in _books) {
      if (b.isbn == isbn) return b;
    }
    return null;
  }

  Borrow? _findActiveLoan(String memberId, String isbn) {
    for (var loan in _activeLoans) {
      if (loan.member.id == memberId && loan.book.isbn == isbn) return loan;
    }
    return null;
  }

  String _formatDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
// -----------------------------------------------------------------------------

void main() {
  final library = Library('City Central Library', dailyFineRate: 2.00);

  library.addBook(Book(isbn: '101', title: 'Clean Code', author: 'Robert Martin'));
  library.addBook(Book(isbn: '102', title: 'Dart Apprentice', author: 'Jonathan Sande'));

  library.registerMember(Member(id: 'M1', name: 'Alice'));
  library.registerMember(Member(id: 'M2', name: 'Bob'));

  // Simulate Alice borrowing a book 20 days ago (with a 14-day limit -> 6 days overdue)
  final twentyDaysAgo = DateTime.now().subtract(const Duration(days: 20));
  library.borrowBook('M1', '101', borrowDate: twentyDaysAgo, loanDays: 14);

  // Bob borrows a book today (not overdue)
  library.borrowBook('M2', '102');

  // Check overdue report
  library.displayOverdueBooks();

  // Alice returns her overdue book today -> triggers fine calculation
  library.returnBook('M1', '101');
}
// -----------------------------------------------------------------------------