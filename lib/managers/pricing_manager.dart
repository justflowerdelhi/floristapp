import '../data/repositories/order_repository.dart';
import '../models/payment_split.dart';
import '../models/walk_in_line_item.dart';

class PricingValidation {
  final bool isValid;
  final String? message;

  const PricingValidation({required this.isValid, this.message});
}

class PricingManager {
  OrderTotals computeTotals(List<WalkInLineItem> lines) {
    var subtotal = 0;
    var gstTotal = 0;
    var discountTotal = 0;

    for (final line in lines) {
      final lineSubtotal = line.unitPricePaise * line.quantity;
      final taxable = lineSubtotal - line.discountPaise;
      final lineGst = (taxable * line.gstPercent) ~/ 100;
      subtotal += lineSubtotal;
      gstTotal += lineGst;
      discountTotal += line.discountPaise;
    }

    final unrounded = subtotal + gstTotal - discountTotal;
    final paise = unrounded % 100;
    final roundOff = paise >= 50 ? (100 - paise) : -paise;
    final grandTotal = unrounded + roundOff;

    return OrderTotals(
      subtotalPaise: subtotal,
      gstTotalPaise: gstTotal,
      discountTotalPaise: discountTotal,
      roundOffPaise: roundOff,
      grandTotalPaise: grandTotal,
    );
  }

  PricingValidation validatePayments({
    required int grandTotalPaise,
    required List<PaymentSplit> payments,
  }) {
    if (payments.isEmpty) {
      return const PricingValidation(
        isValid: false,
        message: 'Please select a payment method',
      );
    }

    final paid = payments.fold<int>(0, (sum, p) => sum + p.amountPaise);
    if (paid != grandTotalPaise) {
      return const PricingValidation(
        isValid: false,
        message: 'Payment total does not match grand total',
      );
    }

    return const PricingValidation(isValid: true);
  }
}
