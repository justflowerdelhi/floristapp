import 'walk_in_enums.dart';

class PaymentSplit {
  final PaymentMethod method;
  final int amountPaise;
  final String? reference;

  const PaymentSplit({
    required this.method,
    required this.amountPaise,
    this.reference,
  });
}
