// lib/features/razorpay_test/presentation/controllers/razorpay_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:subcare/views/payment/create_order_response.dart';
import 'package:subcare/views/payment/razorpay_service.dart';



/// Possible states for the payment flow.
enum PaymentStatus {
  idle,
  creatingOrder,
  awaitingPayment,
  success,
  failure,
}

class RazorpayController extends GetxController {
  // ── Dependencies ──────────────────────────────────────────────────────────
  final RazorpayApiService _apiService;
  late final Razorpay _razorpay;

  // ── Observable state ──────────────────────────────────────────────────────
  final Rx<PaymentStatus> paymentStatus = PaymentStatus.idle.obs;
  final RxString statusMessage = ''.obs;

  /// Holds the last successful order response for display/debugging.
  final Rx<CreateOrderResponse?> lastOrderResponse =
      Rx<CreateOrderResponse?>(null);

  /// Payment amount in rupees shown on the screen.
  static const int paymentAmountRupees = 500;

  // ── Constructor ───────────────────────────────────────────────────────────
  RazorpayController({RazorpayApiService? apiService})
      : _apiService = apiService ?? RazorpayApiService();

  // ── Lifecycle ─────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    _initRazorpay();
  }

  @override
  void onClose() {
    _razorpay.clear();
    _apiService.dispose();
    super.onClose();
  }

  // ── Razorpay SDK setup ────────────────────────────────────────────────────
  void _initRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  // ── Public API ────────────────────────────────────────────────────────────

  /// Entry point: called when the user taps "Pay ₹500".
  Future<void> initiatePayment() async {
    if (paymentStatus.value == PaymentStatus.creatingOrder ||
        paymentStatus.value == PaymentStatus.awaitingPayment) {
      return; // Prevent double-tap.
    }

    _setStatus(PaymentStatus.creatingOrder, 'Creating order…');

    try {
      final request = const CreateOrderRequest(amount: paymentAmountRupees);
      final response = await _apiService.createOrder(request);

      lastOrderResponse.value = response;
      _debugLog('Order created: $response');

      _setStatus(PaymentStatus.awaitingPayment, 'Opening payment gateway…');
      _openRazorpayCheckout(response);
    } on ApiException catch (e) {
      _debugLog('ApiException: $e');
      _setStatus(PaymentStatus.failure, e.message);
      _showSnackbar(
        title: 'Order Failed',
        message: e.message,
        isSuccess: false,
      );
    } on NetworkException catch (e) {
      _debugLog('NetworkException: $e');
      _setStatus(PaymentStatus.failure, e.message);
      _showSnackbar(
        title: 'Network Error',
        message: e.message,
        isSuccess: false,
      );
    } catch (e) {
      _debugLog('Unexpected error during order creation: $e');
      _setStatus(PaymentStatus.failure, 'Unexpected error. Please try again.');
      _showSnackbar(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
    }
  }

  // ── Razorpay checkout ─────────────────────────────────────────────────────
  void _openRazorpayCheckout(CreateOrderResponse order) {
    // Razorpay expects amount in paise (1 INR = 100 paise).
    final int amountInPaise = order.amount * 100;

    final options = <String, dynamic>{
      'key': order.key,
      'amount': amountInPaise,
      'order_id': order.orderId,
      'name': 'My Test Store',
      'description': 'Test Payment of ₹${order.amount}',
      'prefill': {
        'contact': '9999999999',
        'email': 'test@example.com',
      },
      'theme': {
        'color': '#4F46E5', // Indigo — matches the app's UI accent.
      },
      // Retry disabled so failure callback always fires cleanly.
      'retry': {'enabled': false},
    };

    _debugLog('Opening Razorpay with options: $options');

    try {
      _razorpay.open(options);
    } catch (e) {
      _debugLog('Failed to open Razorpay: $e');
      _setStatus(PaymentStatus.failure, 'Could not open payment gateway.');
      _showSnackbar(
        title: 'Gateway Error',
        message: 'Could not open Razorpay. Please try again.',
        isSuccess: false,
      );
    }
  }

  // ── Razorpay callbacks ────────────────────────────────────────────────────

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    _debugLog('──────────────────────────────────────');
    _debugLog('PAYMENT SUCCESS');
    _debugLog('  paymentId : ${response.paymentId}');
    _debugLog('  orderId   : ${response.orderId}');
    _debugLog('  signature : ${response.signature}');
    _debugLog('  data      : ${response.data}');
    _debugLog('──────────────────────────────────────');

    _setStatus(PaymentStatus.success, 'Payment successful!');
    _showSnackbar(
      title: '🎉 Payment Successful',
      message: 'Payment ID: ${response.paymentId ?? "N/A"}',
      isSuccess: true,
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _debugLog('──────────────────────────────────────');
    _debugLog('PAYMENT FAILURE');
    _debugLog('  code    : ${response.code}');
    _debugLog('  message : ${response.message}');
    _debugLog('  error   : ${response.error}');
    _debugLog('──────────────────────────────────────');

    final userMessage = response.message?.isNotEmpty == true
        ? response.message!
        : 'Payment was not completed.';

    _setStatus(PaymentStatus.failure, userMessage);
    _showSnackbar(
      title: '❌ Payment Failed',
      message: userMessage,
      isSuccess: false,
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _debugLog('──────────────────────────────────────');
    _debugLog('EXTERNAL WALLET SELECTED');
    _debugLog('  walletName: ${response.walletName}');
    _debugLog('──────────────────────────────────────');

    final walletName = response.walletName ?? 'External wallet';
    _setStatus(PaymentStatus.idle, 'Redirecting to $walletName…');
    _showSnackbar(
      title: 'External Wallet',
      message: 'Redirecting to $walletName…',
      isSuccess: true,
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  void resetStatus() => _setStatus(PaymentStatus.idle, '');

  void _setStatus(PaymentStatus status, String message) {
    paymentStatus.value = status;
    statusMessage.value = message;
  }

  void _showSnackbar({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    // Dismiss any existing snackbar first.
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isSuccess
          ? Colors.green.shade700
          : Colors.red.shade700,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 4),
      icon: Icon(
        isSuccess ? Icons.check_circle_outline : Icons.error_outline,
        color: Colors.white,
        size: 28,
      ),
    );
  }

  void _debugLog(String message) {
    assert(() {
      // ignore: avoid_print
      print('[RazorpayController] $message');
      return true;
    }());
  }
}