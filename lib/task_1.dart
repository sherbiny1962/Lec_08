void main() {
  // create  customer
  var customer1 = Customer(name: 'Sameeha', customerId: 'CId101');
  var savings = BankAccount(accountNumber: 'ACC-001', initialBalance: 500.0);
  var checking = BankAccount(accountNumber: 'ACC-002', initialBalance: 150.0);

  customer1.addAccount(savings);
  customer1.addAccount(checking);

  // check 
  var otherAccount = BankAccount(
    accountNumber: 'ACC-999',
    initialBalance: 1000.0,
  );

  // transfer
  print('\n--- transfer ---');
  customer1.transfer(from: savings, to: checking, amount: 200.0);
  customer1.transfer(from: savings, to: checking, amount: 900.0);
  customer1.transfer(from: savings, to: otherAccount, amount: 50.0);

  // balance
  print('\n--- updateds ---');
  customer1.showAccounts();
}

// ===========================================================================
class BankAccount {
  final String accountNumber;
  double _balance;

  BankAccount({required this.accountNumber, double initialBalance = 0.0})
    : _balance = initialBalance >= 0 ? initialBalance : 0.0;

  double get balance => _balance;

  void deposit(double amount) {
    if (amount > 0) {
      _balance += amount;
      print(
        '[$accountNumber] deposited \$${amount.toStringAsFixed(2)}. new balance: \$${_balance.toStringAsFixed(2)}',
      );
    } else {
      print(
        '[$accountNumber] deposit failed: amount must be greater than zero.',
      );
    }
  }

  // check available balance
  bool withdraw(double amount) {
    if (amount <= 0) {
      print(
        '[$accountNumber] withdrawal rejected: amount must be greater than zero.',
      );
      return false;
    } else if (amount > _balance) {
      print(
        '[$accountNumber] withdrawal rejected: not enough balance (Balance: \$${_balance.toStringAsFixed(2)}).',
      );
      return false;
    } else {
      _balance -= amount;
      print(
        '[$accountNumber] Withdrew \$${amount.toStringAsFixed(2)}. new balance: \$${_balance.toStringAsFixed(2)}',
      );
      return true;
    }
  }

  @override
  String toString() {
    return 'account $accountNumber | balance: \$${_balance.toStringAsFixed(2)}';
  }
}

// ===========================================================================
class Customer {
  final String name;
  final String customerId;
  final List<BankAccount> _accounts = [];

  Customer({required this.name, required this.customerId});

  void addAccount(BankAccount account) {
    _accounts.add(account);
    print('Added ${account.accountNumber} to $name.');
  }

  // transfer money between two accounts
  void transfer({
    required BankAccount from,
    required BankAccount to,
    required double amount,
  }) {
    // check customer of the two accounts
    if (!_accounts.contains(from) || !_accounts.contains(to)) {
      print('transfer failed: both accounts must belong to $name.');
      return;
    }

    // check transferring to same account
    if (from == to) {
      print('transfer failed: cannot transfer to the same account.');
      return;
    }

    // withdraw from the source account; only deposit if withdrawal succeeds
    /* print('Initiating transfer of \$${amount.toStringAsFixed(2)} from ${from.accountNumber} to ${to.accountNumber}...');
    if (from.withdraw(amount)) {
      to.deposit(amount);
      print('Transfer complete!');
    } else {
      print('Transfer aborted.');
    } */
  }

  void showAccounts() {
    print('customer: $name (ID: $customerId)');
    if (_accounts.isEmpty) {
      print('no accounts found.');
      return;
    }

    for (var account in _accounts) {
      print(' - $account');
    }
  }
}
// ===========================================================================
