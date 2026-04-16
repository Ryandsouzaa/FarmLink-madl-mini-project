import '../models/customer_checkout.dart';

abstract class CustomerPaymentService {
  Future<CustomerCheckoutData> fetchCheckout({
    required CustomerCheckoutData checkoutData,
  });

  Future<void> submitPayment({
    required CustomerCheckoutData checkoutData,
    required PaymentMethodType method,
    required String? mobileNumber,
  });
}
