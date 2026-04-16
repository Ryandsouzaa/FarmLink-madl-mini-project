import '../models/customer_checkout.dart';
import 'customer_payment_service.dart';

class MockCustomerPaymentService implements CustomerPaymentService {
  @override
  Future<CustomerCheckoutData> fetchCheckout({
    required CustomerCheckoutData checkoutData,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return checkoutData;
  }

  @override
  Future<void> submitPayment({
    required CustomerCheckoutData checkoutData,
    required PaymentMethodType method,
    required String? mobileNumber,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 420));

    if (method != PaymentMethodType.cashOnDelivery &&
        (mobileNumber ?? '').trim().isEmpty) {
      throw StateError('Mobile number is required for this payment method.');
    }

    if (checkoutData.total <= 0) {
      throw StateError('Nothing to pay. Cart total must be greater than zero.');
    }
  }
}
