abstract class Vehicle {
  final String id;
  final String brand;
  final String model;
  final double dailyRate;
  bool _isAvailable = true;

  Vehicle({
    required this.id,
    required this.brand,
    required this.model,
    required this.dailyRate
  });

  bool get isAvailable => _isAvailable;

  void markRented() => _isAvailable = false;
  void markReturned() => _isAvailable = true;

  double calculateRentalCost(int days);

  String details();

  @override
  String toString() {
    final status = _isAvailable ? 'Available' : 'Rented';
    return '[$id] $brand $model ($status) - \$${dailyRate.toStringAsFixed(2)}/day';
  }
}
// -----------------------------------------------------------------------------

class Car extends Vehicle {
  final int doors;
  final double insurancePerDay;

  Car({
    required super.id,
    required super.brand,
    required super.model,
    required super.dailyRate,
    required this.doors,
    this.insurancePerDay = 12.0,
  });

  @override
  double calculateRentalCost(int days) {
    return (dailyRate + insurancePerDay) * days;
  }

  @override
  String details() => '${super.toString()} | Doors: $doors | Insurance: \$${insurancePerDay.toStringAsFixed(2)}/day';
}
// -----------------------------------------------------------------------------

class Motorcycle extends Vehicle {
  // final bool hasSidecar;
  final double helmetFee;

  Motorcycle({
    required super.id,
    required super.brand,
    required super.model,
    required super.dailyRate,
    // this.hasSidecar = false,
    this.helmetFee = 10.0,
  });

  @override
  double calculateRentalCost(int days) {
    // final sidecarExtra = hasSidecar ? 8.0 * days : 0.0;
    return (dailyRate * days) + helmetFee /*+ sidecarExtra*/;
  }

  @override
  String details() =>
      '${super.toString()} | Sidecar: ${1<0 ? "Yes" : "No"} | Helmet fee: \$${helmetFee.toStringAsFixed(2)}';
}
// -----------------------------------------------------------------------------

class Truck extends Vehicle {
  final double payloadTons;
  final double tonnageRatePerDay;

  Truck({
    required super.id,
    required super.brand,
    required super.model,
    required super.dailyRate,
    required this.payloadTons,
    this.tonnageRatePerDay = 15.0,
  });

  @override
  double calculateRentalCost(int days) {
    return (dailyRate + (payloadTons * tonnageRatePerDay)) * days;
  }

  @override
  String details() =>
      '${super.toString()} | Payload: ${payloadTons}t | Rate: \$${tonnageRatePerDay.toStringAsFixed(2)}/ton/day';
}
// -----------------------------------------------------------------------------

class Customer {
  final String id;
  final String name;
  final List<String> _activeVehicleIds = [];

  Customer({required this.id, required this.name});

  List<String> get activeVehicleIds => List.unmodifiable(_activeVehicleIds);

  void addRental(String vehicleId) => _activeVehicleIds.add(vehicleId);
  void removeRental(String vehicleId) => _activeVehicleIds.remove(vehicleId);

  @override
  String toString() => '$name ($id) - Active rentals: ${_activeVehicleIds.length}';
}
// -----------------------------------------------------------------------------

class RentalAgency {
  final List<Vehicle> _vehicles = [];
  final List<Customer> _customers = [];

  void addVehicle(Vehicle vehicle) => _vehicles.add(vehicle);
  void addCustomer(Customer customer) => _customers.add(customer);
// ------------------------------
  Vehicle? _findVehicle(String id) {
    for (final v in _vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }
// ------------------------------
  Customer? _findCustomer(String id) {
    for (final c in _customers) {
      if (c.id == id) return c;
    }
    return null;
  }
// ------------------------------
  void rentVehicle({
    required String customerId,
    required String vehicleId,
    required int days,
  }) {
    if (days <= 0) {
      print('Rental days must be greater than 0.');
      return;
    }

    final customer = _findCustomer(customerId);
    if (customer == null) {
      print('Customer $customerId not found.');
      return;
    }

    final vehicle = _findVehicle(vehicleId);
    if (vehicle == null) {
      print('Vehicle $vehicleId not found.');
      return;
    }

    if (!vehicle.isAvailable) {
      print('Vehicle ${vehicle.id} is currently rented.');
      return;
    }

    final totalCost = vehicle.calculateRentalCost(days);
    vehicle.markRented();
    customer.addRental(vehicle.id);

    print(
      'Rented ${vehicle.brand} ${vehicle.model} (${vehicle.id}) to ${customer.name} '
      'for $days day(s). Total: \$${totalCost.toStringAsFixed(2)}',
    );
  }
// ------------------------------
  void returnVehicle({
    required String customerId,
    required String vehicleId,
  }) {
    final customer = _findCustomer(customerId);
    final vehicle = _findVehicle(vehicleId);

    if (customer == null || vehicle == null) {
      print('Invalid customer or vehicle ID.');
      return;
    }

    if (!customer.activeVehicleIds.contains(vehicleId)) {
      print('${customer.name} does not have an active rental for $vehicleId.');
      return;
    }

    vehicle.markReturned();
    customer.removeRental(vehicleId);
    print('Returned ${vehicle.brand} ${vehicle.model} (${vehicle.id}) from ${customer.name}.');
  }
// ------------------------------
  void printFleet() {
    print('--- Fleet ---');
    for (final v in _vehicles) {
      print(v.details());
    }
  }
}
// -----------------------------------------------------------------------------

void main() {
  final agency = RentalAgency();

  agency.addVehicle(
    Car(id: 'C1', brand: 'Toyota', model: 'Corolla', dailyRate: 45, doors: 4),
  );
  agency.addVehicle(
    Motorcycle(id: 'M1', brand: 'Honda', model: 'CB500F', dailyRate: 30/*, hasSidecar: false*/),
  );
  agency.addVehicle(
    Truck(id: 'T1', brand: 'Volvo', model: 'FH16', dailyRate: 110, payloadTons: 12),
  );

  agency.addCustomer(Customer(id: 'CU1', name: 'Sara'));

  agency.printFleet();

  agency.rentVehicle(customerId: 'CU1', vehicleId: 'C1', days: 3);
  agency.rentVehicle(customerId: 'CU1', vehicleId: 'M1', days: 2);
  agency.rentVehicle(customerId: 'CU1', vehicleId: 'T1', days: 1);

  // Trying to rent an already-rented vehicle
  agency.rentVehicle(customerId: 'CU1', vehicleId: 'C1', days: 1);

  agency.returnVehicle(customerId: 'CU1', vehicleId: 'C1');
  agency.printFleet();
}
// -----------------------------------------------------------------------------