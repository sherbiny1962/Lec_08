void main() {
  // 1. Create a customer and accounts
  var customer1 = Customer(name: 'Sara', customerId: 'C101');
  var savings = BankAccount(accountNumber: 'ACC-001', initialBalance: 500.0);
  var checking = BankAccount(accountNumber: 'ACC-002', initialBalance: 150.0);

  customer1.addAccount(savings);
  customer1.addAccount(checking);

  // Another customer's account (to test security validation)
  var otherAccount = BankAccount(accountNumber: 'ACC-999', initialBalance: 1000.0);

  // 2. Perform transfers
  print('\n--- Transfers ---');
  customer1.transfer(from: savings, to: checking, amount: 200.0); // Succeeds
  customer1.transfer(from: savings, to: checking, amount: 900.0); // Fails: insufficient funds
  customer1.transfer(from: savings, to: otherAccount, amount: 50.0); // Fails: not Sara's account

  // 3. Check final balances
  print('\n--- Updated Summary ---');
  customer1.showAccounts();
}

// ==========================================
// 1. BankAccount Class
// ==========================================
class BankAccount {
  final String accountNumber;
  double _balance;

  BankAccount({
    required this.accountNumber,
    double initialBalance = 0.0,
  }) : _balance = initialBalance >= 0 ? initialBalance : 0.0;

  double get balance => _balance;

  void deposit(double amount) {
    if (amount > 0) {
      _balance += amount;
      print('[$accountNumber] Deposited \$${amount.toStringAsFixed(2)}. New balance: \$${_balance.toStringAsFixed(2)}');
    } else {
      print('[$accountNumber] Deposit failed: Amount must be greater than zero.');
    }
  }

  // Updated to return 'true' if successful, or 'false' if it fails
  bool withdraw(double amount) {
    if (amount <= 0) {
      print('[$accountNumber] Withdrawal failed: Amount must be greater than zero.');
      return false;
    } else if (amount > _balance) {
      print('[$accountNumber] Withdrawal failed: Insufficient funds (Balance: \$${_balance.toStringAsFixed(2)}).');
      return false;
    } else {
      _balance -= amount;
      print('[$accountNumber] Withdrew \$${amount.toStringAsFixed(2)}. New balance: \$${_balance.toStringAsFixed(2)}');
      return true;
    }
  }

  @override
  String toString() {
    return 'Account $accountNumber | Balance: \$${_balance.toStringAsFixed(2)}';
  }
}

// ==========================================
// 2. Customer Class
// ==========================================
class Customer {
  final String name;
  final String customerId;
  final List<BankAccount> _accounts = [];

  Customer({
    required this.name,
    required this.customerId,
  });

  void addAccount(BankAccount account) {
    _accounts.add(account);
    print('Added ${account.accountNumber} to $name.');
  }

  // New Method: Transfer money between two accounts owned by this customer
  void transfer({
    required BankAccount from,
    required BankAccount to,
    required double amount,
  }) {
    // 1. Check that both accounts actually belong to this customer
    if (!_accounts.contains(from) || !_accounts.contains(to)) {
      print('Transfer failed: Both accounts must belong to $name.');
      return;
    }

    // 2. Prevent transferring to the exact same account
    if (from == to) {
      print('Transfer failed: Cannot transfer to the same account.');
      return;
    }

    // 3. Withdraw from the source account; only deposit if withdrawal succeeds
    print('Initiating transfer of \$${amount.toStringAsFixed(2)} from ${from.accountNumber} to ${to.accountNumber}...');
    if (from.withdraw(amount)) {
      to.deposit(amount);
      print('Transfer complete!');
    } else {
      print('Transfer aborted.');
    }
  }

  void showAccounts() {
    print('Customer: $name (ID: $customerId)');
    if (_accounts.isEmpty) {
      print('No accounts found.');
      return;
    }

    for (var account in _accounts) {
      print(' - $account');
    }
  }
}