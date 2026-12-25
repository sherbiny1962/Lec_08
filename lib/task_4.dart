// ==========================================
// 1. PRODUCT & CART ITEM MODELS
// ==========================================

class Product {
  final String id;
  final String name;
  final double price;
  int _stock; // Private variable to protect stock integrity

  Product({
    required this.id,
    required this.name,
    required this.price,
    required int stock,
  }) : _stock = stock >= 0 ? stock : 0;

  // Getter to read stock safely
  int get stock => _stock;

  // Method to reduce stock safely
  bool reduceStock(int quantity) {
    if (quantity <= 0 || quantity > _stock) {
      return false;
    }
    _stock -= quantity;
    return true;
  }

  @override
  String toString() => '$name (\$${price.toStringAsFixed(2)}) - Stock: $_stock';
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, required this.quantity});

  double get subtotal => product.price * quantity;
}

// ==========================================
// 2. DISCOUNTS (Polymorphism)
// ==========================================

abstract class Discount {
  String get description;
  double apply(double amount);
}

class PercentageDiscount implements Discount {
  final double percentage; // e.g., 10 for 10%

  PercentageDiscount(this.percentage);

  @override
  String get description => '${percentage.toStringAsFixed(0)}% Off';

  @override
  double apply(double amount) {
    final discountAmount = amount * (percentage / 100);
    return (amount - discountAmount).clamp(0, double.infinity);
  }
}

class FixedAmountDiscount implements Discount {
  final double discountAmount;

  FixedAmountDiscount(this.discountAmount);

  @override
  String get description => '\$${discountAmount.toStringAsFixed(2)} Off';

  @override
  double apply(double amount) {
    return (amount - discountAmount).clamp(0, double.infinity);
  }
}

// ==========================================
// 3. PAYMENT METHODS (Polymorphism)
// ==========================================

abstract class PaymentMethod {
  String get methodName;
  bool processPayment(double amount);
}

class CreditCardPayment implements PaymentMethod {
  final String cardNumber;
  double availableLimit;

  CreditCardPayment({required this.cardNumber, required this.availableLimit});

  @override
  String get methodName => 'Credit Card (**** ${cardNumber.substring(cardNumber.length - 4)})';

  @override
  bool processPayment(double amount) {
    if (amount <= availableLimit) {
      availableLimit -= amount;
      return true;
    }
    return false;
  }
}

class WalletPayment implements PaymentMethod {
  double balance;

  WalletPayment({required this.balance});

  @override
  String get methodName => 'Digital Wallet';

  @override
  bool processPayment(double amount) {
    if (amount <= balance) {
      balance -= amount;
      return true;
    }
    return false;
  }
}

// ==========================================
// 4. SHOPPING CART
// ==========================================

class ShoppingCart {
  // Using a Map with Product ID as key makes looking up items fast and easy
  final Map<String, CartItem> _items = {};

  void addProduct(Product product, int quantity) {
    if (quantity <= 0) {
      print('❌ Error: Quantity must be greater than zero.');
      return;
    }

    int currentQtyInCart = _items[product.id]?.quantity ?? 0;
    if (currentQtyInCart + quantity > product.stock) {
      print('❌ Error: Not enough stock for ${product.name}. Available: ${product.stock}');
      return;
    }

    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += quantity;
    } else {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    }
    print('🛒 Added $quantity x ${product.name} to cart.');
  }

  void updateQuantity(String productId, int newQuantity) {
    if (!_items.containsKey(productId)) {
      print('❌ Error: Product not found in cart.');
      return;
    }

    if (newQuantity <= 0) {
      removeProduct(productId);
      return;
    }

    final item = _items[productId]!;
    if (newQuantity > item.product.stock) {
      print('❌ Error: Cannot set quantity to $newQuantity. Only ${item.product.stock} in stock.');
      return;
    }

    item.quantity = newQuantity;
    print('🔄 Updated ${item.product.name} quantity to $newQuantity.');
  }

  void removeProduct(String productId) {
    if (_items.containsKey(productId)) {
      final removed = _items.remove(productId)!;
      print('🗑️ Removed ${removed.product.name} from cart.');
    } else {
      print('❌ Error: Product not found in cart.');
    }
  }

  double get subtotal {
    double total = 0;
    for (var item in _items.values) {
      total += item.subtotal;
    }
    return total;
  }

  bool get isEmpty => _items.isEmpty;
  List<CartItem> get items => _items.values.toList();

  void clear() => _items.clear();
}

// ==========================================
// 5. ORDER & CHECKOUT SYSTEM
// ==========================================

class Order {
  final ShoppingCart cart;
  final Discount? discount;
  final PaymentMethod paymentMethod;

  Order({
    required this.cart,
    this.discount,
    required this.paymentMethod,
  });

  double calculateFinalTotal() {
    double total = cart.subtotal;
    if (discount != null) {
      total = discount!.apply(total);
    }
    return total;
  }

  void checkout() {
    print('\n--- Starting Checkout ---');

    if (cart.isEmpty) {
      print('❌ Checkout failed: Your cart is empty.');
      return;
    }

    // 1. Verify stock is still available before charging
    for (var item in cart.items) {
      if (item.quantity > item.product.stock) {
        print('❌ Checkout failed: ${item.product.name} went out of stock.');
        return;
      }
    }

    // 2. Calculate prices
    double rawTotal = cart.subtotal;
    double finalTotal = calculateFinalTotal();

    print('Subtotal: \$${rawTotal.toStringAsFixed(2)}');
    if (discount != null) {
      print('Discount Applied (${discount!.description}): -\$${(rawTotal - finalTotal).toStringAsFixed(2)}');
    }
    print('Total to Pay: \$${finalTotal.toStringAsFixed(2)}');

    // 3. Process Payment
    bool paymentSuccess = paymentMethod.processPayment(finalTotal);

    if (!paymentSuccess) {
      print('❌ Payment declined via ${paymentMethod.methodName}. Stock was not changed.');
      return;
    }

    // 4. Deduct stock & clear cart ONLY after successful payment
    for (var item in cart.items) {
      item.product.reduceStock(item.quantity);
    }
    cart.clear();

    print('✅ Payment successful via ${paymentMethod.methodName}! Order confirmed.');
  }
}

// ==========================================
// 6. MAIN EXECUTION (Testing the System)
// ==========================================

void main() {
  // 1. Setup Store Inventory
  final laptop = Product(id: 'P1', name: 'Laptop', price: 1000.0, stock: 5);
  final mouse = Product(id: 'P2', name: 'Wireless Mouse', price: 50.0, stock: 10);
  final keyboard = Product(id: 'P3', name: 'Mechanical Keyboard', price: 120.0, stock: 2);

  print('--- Initial Store Inventory ---');
  print(laptop);
  print(mouse);
  print(keyboard);
  print('');

  // 2. Customer creates a cart and adds items
  final cart = ShoppingCart();
  cart.addProduct(laptop, 1);
  cart.addProduct(mouse, 2);
  cart.addProduct(keyboard, 5); // Fails: Only 2 in stock

  // 3. Update & remove items
  cart.updateQuantity('P2', 3); // Update mouse quantity to 3
  cart.removeProduct('P99');    // Fails: Invalid ID

  // 4. Attempt checkout with insufficient wallet funds
  final poorWallet = WalletPayment(balance: 200.0);
  final failedOrder = Order(
    cart: cart,
    discount: PercentageDiscount(10), // 10% off
    paymentMethod: poorWallet,
  );
  failedOrder.checkout(); // Should fail and keep stock untouched

  // 5. Attempt checkout with a valid Credit Card
  final creditCard = CreditCardPayment(cardNumber: '1234567812349876', availableLimit: 2000.0);
  final successfulOrder = Order(
    cart: cart,
    discount: FixedAmountDiscount(150.0), // $150 off
    paymentMethod: creditCard,
  );
  successfulOrder.checkout(); // Should succeed and deduct stock

  // 6. Verify updated store inventory
  print('\n--- Updated Store Inventory ---');
  print(laptop); // Stock should now be 4
  print(mouse);  // Stock should now be 7
  print(keyboard);
}