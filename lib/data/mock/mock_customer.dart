import '../models/customer_profile.dart';

abstract final class MockCustomer {
  static const rina = CustomerProfile(
    name: 'Rina',
    level: 3,
    railPoints: 1250,
    balanceRupiah: 0,
  );
}
