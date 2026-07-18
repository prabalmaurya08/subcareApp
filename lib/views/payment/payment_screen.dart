// lib/features/razorpay_test/presentation/screens/payment_test_screen.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subcare/views/payment/payment_controller.dart';



class PaymentTestScreen extends StatelessWidget {
  const PaymentTestScreen({super.key});

  // Lazily find or create the controller.
  RazorpayController get _c => Get.put(RazorpayController());

  @override
  Widget build(BuildContext context) {
    // Ensure controller is registered.
    Get.put(RazorpayController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      appBar: AppBar(
        title: const Text(
          'Razorpay Test',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        backgroundColor: const Color(0xFF4F46E5),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: GetBuilder<RazorpayController>(
        init: RazorpayController(),
        builder: (controller) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderCard(),
              const SizedBox(height: 24),
              _OrderInfoCard(controller),
              const SizedBox(height: 24),
              _PayButton(controller),
              const SizedBox(height: 16),
              _StatusCard(controller),
              const SizedBox(height: 24),
              _DebugCard(controller),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Header card ──────────────────────────────────────────────────────────────

class _HeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4F46E5).withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.payment, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Testing',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Razorpay + Django backend',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _InfoRow(
            icon: Icons.security,
            label: 'Mode',
            value: 'TEST (rzp_test_*)',
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.link,
            label: 'Backend',
            value: 'Django via ngrok',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white54, size: 16),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(color: Colors.white54, fontSize: 13),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ── Order info card ──────────────────────────────────────────────────────────

class _OrderInfoCard extends StatelessWidget {
  final RazorpayController controller;
  const _OrderInfoCard(this.controller);

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Details',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E1B4B),
            ),
          ),
          const Divider(height: 24),
          _DetailRow(
            label: 'Amount',
            value:
                '₹${RazorpayController.paymentAmountRupees}',
            valueStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF4F46E5),
            ),
          ),
          const SizedBox(height: 8),
          _DetailRow(label: 'Currency', value: 'INR'),
          const SizedBox(height: 8),
          _DetailRow(label: 'Description', value: 'Test Payment'),
          const SizedBox(height: 8),
          _DetailRow(label: 'Email', value: 'test@example.com'),
          const SizedBox(height: 8),
          _DetailRow(label: 'Contact', value: '9999999999'),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? valueStyle;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: valueStyle ??
              const TextStyle(
                color: Color(0xFF1F2937),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

// ── Pay button ───────────────────────────────────────────────────────────────

class _PayButton extends StatelessWidget {
  final RazorpayController controller;
  const _PayButton(this.controller);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = controller.paymentStatus.value;
      final isBusy = status == PaymentStatus.creatingOrder ||
          status == PaymentStatus.awaitingPayment;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: isBusy
              ? []
              : [
                  BoxShadow(
                    color: const Color(0xFF4F46E5).withOpacity(0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: ElevatedButton(
          onPressed: isBusy ? null : controller.initiatePayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F46E5),
            disabledBackgroundColor: const Color(0xFF9CA3AF),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: isBusy
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      status == PaymentStatus.creatingOrder
                          ? 'Creating Order…'
                          : 'Opening Gateway…',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline, size: 20),
                    SizedBox(width: 10),
                    Text(
                      'Pay ₹500',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
        ),
      );
    });
  }
}

// ── Status card ──────────────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  final RazorpayController controller;
  const _StatusCard(this.controller);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = controller.paymentStatus.value;
      final message = controller.statusMessage.value;

      if (status == PaymentStatus.idle || message.isEmpty) {
        return const SizedBox.shrink();
      }

      final (Color bg, Color fg, IconData icon) = switch (status) {
        PaymentStatus.success => (
            const Color(0xFFD1FAE5),
            const Color(0xFF065F46),
            Icons.check_circle_outline,
          ),
        PaymentStatus.failure => (
            const Color(0xFFFEE2E2),
            const Color(0xFF991B1B),
            Icons.error_outline,
          ),
        _ => (
            const Color(0xFFEFF6FF),
            const Color(0xFF1E40AF),
            Icons.info_outline,
          ),
      };

      return AnimatedOpacity(
        opacity: 1,
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: fg.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Icon(icon, color: fg, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: fg,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (status == PaymentStatus.success ||
                  status == PaymentStatus.failure)
                GestureDetector(
                  onTap: controller.resetStatus,
                  child: Icon(Icons.close, color: fg, size: 18),
                ),
            ],
          ),
        ),
      );
    });
  }
}

// ── Debug card ───────────────────────────────────────────────────────────────

class _DebugCard extends StatelessWidget {
  final RazorpayController controller;
  const _DebugCard(this.controller);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final order = controller.lastOrderResponse.value;
      if (order == null) return const SizedBox.shrink();

      return _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'DEBUG',
                    style: TextStyle(
                      color: Color(0xFF92400E),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Last Order Response',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E1B4B),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            _DebugRow(label: 'status', value: order.status),
            _DebugRow(label: 'message', value: order.message),
            _DebugRow(label: 'order_id', value: order.orderId),
            _DebugRow(label: 'amount', value: '${order.amount} (₹)'),
            _DebugRow(label: 'key', value: order.key),
          ],
        ),
      );
    });
  }
}

class _DebugRow extends StatelessWidget {
  final String label;
  final String value;
  const _DebugRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 12,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF1F2937),
                fontSize: 12,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared card widget ────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}