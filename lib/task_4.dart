void main() {
  // stock
  final laptop = Product(id: 'P1', name: 'Laptop', price: 1000.0, stock: 5);
  final mouse = Product(id: 'P2', name: 'mouse', price: 50.0, stock: 10);
  final keyboard = Product(id: 'P3', name: 'keyboard', price: 120.0, stock: 2);

  print('--- primary stock ---');
  print(laptop);
  print(mouse);
  print(keyboard);
  print('');

  // add items to cart
  final cart = ShoppingCart();
  cart.addProduct(laptop, 1);
  cart.addProduct(mouse, 2);
  cart.addProduct(keyboard, 5);

  // update cart
  cart.updateQuantity('P2', 3);
  cart.removeProduct('P99');

  // check fund at checkout
  final poorWallet = Instapay(balance: 200.0);
  final failedOrder = Order(
    cart: cart,
    discount: PercentageDiscount(10),
    paymentMethod: poorWallet,
  );
  failedOrder.checkout();

  // checkout with Credit Card
  final creditCard = CreditCardPayment(
    cardNumber: '1234567812349876',
    availableLimit: 2000.0,
  );
  final successfulOrder = Order(
    cart: cart,
    discount: FixedAmountDiscount(150.0),
    paymentMethod: creditCard,
  );
  successfulOrder.checkout();

  // update stock
  print('\n--- updated stock ---');
  print(laptop);
  print(mouse);
  print(keyboard);
}

// ===========================================================================
class Product {
  final String id;
  final String name;
  final double price;
  int _stock;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required int stock,
  }) : _stock = stock >= 0 ? stock : 0;

  int get stock => _stock;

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

// -----------------------------------------------------
class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, required this.quantity});

  double get subtotal => product.price * quantity;
}

// ===========================================================================
abstract class Discount {
  String get description;
  double apply(double amount);
}

// -----------------------------------------------------
class PercentageDiscount implements Discount {
  final double percentage;

  PercentageDiscount(this.percentage);

  @override
  String get description => '${percentage.toStringAsFixed(0)}% Off';

  @override
  double apply(double amount) {
    final discountAmount = amount * (percentage / 100);
    return (amount - discountAmount).clamp(0, double.infinity);
  }
}

// -----------------------------------------------------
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

// ===========================================================================
abstract class PaymentMethod {
  String get methodName;
  bool processPayment(double amount);
}

// -----------------------------------------------------
class CreditCardPayment implements PaymentMethod {
  final String cardNumber;
  double availableLimit;

  CreditCardPayment({required this.cardNumber, required this.availableLimit});

  @override
  String get methodName =>
      'Credit Card (**** ${cardNumber.substring(cardNumber.length - 4)})';

  @override
  bool processPayment(double amount) {
    if (amount <= availableLimit) {
      availableLimit -= amount;
      return true;
    }
    return false;
  }
}

// -----------------------------------------------------
class Instapay implements PaymentMethod {
  double balance;

  Instapay({required this.balance});

  @override
  String get methodName => 'Instapay';

  @override
  bool processPayment(double amount) {
    if (amount <= balance) {
      balance -= amount;
      return true;
    }
    return false;
  }
}

// ===========================================================================
class ShoppingCart {
  final Map<String, CartItem> _items = {};

  void addProduct(Product product, int quantity) {
    if (quantity <= 0) {
      print(' error: quantity must be greater than zero.');
      return;
    }

    int currentQtyInCart = _items[product.id]?.quantity ?? 0;
    if (currentQtyInCart + quantity > product.stock) {
      print(
        ' error: not enough stock for ${product.name}. available: ${product.stock}',
      );
      return;
    }

    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += quantity;
    } else {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    }
    print(' added $quantity x ${product.name} to cart.');
  }

  void updateQuantity(String productId, int newQuantity) {
    if (!_items.containsKey(productId)) {
      print(' error: product not found in cart.');
      return;
    }

    if (newQuantity <= 0) {
      removeProduct(productId);
      return;
    }

    final item = _items[productId]!;
    if (newQuantity > item.product.stock) {
      print(
        ' error: cannot set quantity to $newQuantity. only ${item.product.stock} in stock.',
      );
      return;
    }

    item.quantity = newQuantity;
    print(' updated ${item.product.name} quantity to $newQuantity.');
  }

  void removeProduct(String productId) {
    if (_items.containsKey(productId)) {
      final removed = _items.remove(productId)!;
      print(' removed ${removed.product.name} from cart.');
    } else {
      print(' error: product not found in cart.');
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

// ===========================================================================
class Order {
  final ShoppingCart cart;
  final Discount? discount;
  final PaymentMethod paymentMethod;

  Order({required this.cart, this.discount, required this.paymentMethod});

  double calculateFinalTotal() {
    double total = cart.subtotal;
    if (discount != null) {
      total = discount!.apply(total);
    }
    return total;
  }

  void checkout() {
    print('\n--- checking out ---');

    if (cart.isEmpty) {
      print(' checkout failed: cart is empty.');
      return;
    }

    // check stock
    for (var item in cart.items) {
      if (item.quantity > item.product.stock) {
        print(' checkout failed: ${item.product.name} no stock found.');
        return;
      }
    }

    // calculate price
    double rawTotal = cart.subtotal;
    double finalTotal = calculateFinalTotal();

    print('subtotal: \$${rawTotal.toStringAsFixed(2)}');
    if (discount != null) {
      print(
        'discount applied (${discount!.description}): -\$${(rawTotal - finalTotal).toStringAsFixed(2)}',
      );
    }
    print('total to Pay: \$${finalTotal.toStringAsFixed(2)}');

    // processing payment
    bool paymentSuccess = paymentMethod.processPayment(finalTotal);

    if (!paymentSuccess) {
      print(
        ' payment cancelled via ${paymentMethod.methodName}. stock was not changed.',
      );
      return;
    }

    // update stock & clear cart
    for (var item in cart.items) {
      item.product.reduceStock(item.quantity);
    }
    cart.clear();

    print(
      ' payment successful via ${paymentMethod.methodName}! order confirmed.',
    );
  }
}
// ===========================================================================