class ApiResponse<T> {
  final bool status;
  final String message;
  final T? data;

  const ApiResponse({required this.status, required this.message, this.data});

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromData,
  ) {
    return ApiResponse<T>(
      status: json['status'] == true || json['status'] == 'true',
      message: json['message']?.toString() ?? '',
      data: json['data'] != null && fromData != null
          ? fromData(json['data'])
          : null,
    );
  }
}

class CreateSubscriptionDto {
  final String name;
  final double amount;
  final String billingCycle; // MONTHLY | YEARLY | WEEKLY
  final String renewalDate; // ISO-8601 e.g. "2025-01-15"
  final bool autoRenew;

  const CreateSubscriptionDto({
    required this.name,
    required this.amount,
    required this.billingCycle,
    required this.renewalDate,
    this.autoRenew = true,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'amount': amount,
    'billingCycle': billingCycle,
    'renewalDate': renewalDate,
    'autoRenew': autoRenew,
  };
}

// ── GET /api/subscription  &  /upcoming ────────────────────────
class SubscriptionResponse {
  final int id;
  final String name;
  final double amount;
  final String billingCycle;
  final String status; // ACTIVE | CANCELLED | EXPIRED
  final String? renewalDate;
  final bool autoRenew;
  final String? notes;

  // Fallback fields to prevent breaking UI
  final String category;
  final String currency;

  const SubscriptionResponse({
    required this.id,
    required this.name,
    required this.amount,
    required this.billingCycle,
    required this.status,
    this.renewalDate,
    this.autoRenew = true,
    this.notes,
    this.category = 'Other',
    this.currency = 'INR',
  });

  factory SubscriptionResponse.fromJson(Map<String, dynamic> json) =>
      SubscriptionResponse(
        id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
        name: json['name']?.toString() ?? 'Unknown',
        amount: double.tryParse(json['amount']?.toString() ?? '0.0') ?? 0.0,
        billingCycle: json['billingCycle']?.toString() ?? 'MONTHLY',
        status: json['status']?.toString() ?? 'ACTIVE',
        renewalDate: json['renewalDate']?.toString(),
        autoRenew: json['autoRenew'] == null
            ? true
            : (json['autoRenew'] == true || json['autoRenew'] == 'true'),
        notes: json['notes']?.toString(),
        category: json['category']?.toString() ?? 'Other',
        currency: json['currency']?.toString() ?? 'INR',
      );

  bool get isActive => status == 'ACTIVE';
  bool get isCancelled => status == 'CANCELLED';

  // Normalised monthly cost for display
  double get monthlyEquivalent {
    switch (billingCycle.toUpperCase()) {
      case 'YEARLY':
        return amount / 12;
      case 'WEEKLY':
        return amount * 4.33;
      default:
        return amount;
    }
  }
}

// ── GET /api/subscription/summary ─────────────────────────────
class SubscriptionSummaryResponse {
  final int totalSubscriptions;
  final int activeSubscriptions;
  final int cancelledSubscriptions;
  final double totalMonthlySpend;
  final double totalYearlySpend;
  final String mostExpensiveCategory;
  final int upcomingRenewalsCount; // renewals in next 7 days

  const SubscriptionSummaryResponse({
    required this.totalSubscriptions,
    required this.activeSubscriptions,
    required this.cancelledSubscriptions,
    required this.totalMonthlySpend,
    required this.totalYearlySpend,
    required this.mostExpensiveCategory,
    required this.upcomingRenewalsCount,
  });

  factory SubscriptionSummaryResponse.fromJson(
    Map<String, dynamic> json,
  ) => SubscriptionSummaryResponse(
    totalSubscriptions:
        json['totalSubscriptions'] as int? ?? json['activeCount'] as int? ?? 0,
    activeSubscriptions: json['activeCount'] as int? ?? 0,
    cancelledSubscriptions: json['cancelledSubscriptions'] as int? ?? 0,
    totalMonthlySpend: (json['monthlySpend'] as num?)?.toDouble() ?? 0.0,
    totalYearlySpend: (json['yearlySpend'] as num?)?.toDouble() ?? 0.0,
    mostExpensiveCategory: json['mostExpensiveCategory'] as String? ?? 'N/A',
    upcomingRenewalsCount: json['upcomingRenewalsCount'] as int? ?? 0,
  );

  // Aliases used by the UI
  double get monthlySpend => totalMonthlySpend;
  double get yearlySpend => totalYearlySpend;
}

// ── Billing cycle helpers ──────────────────────────────────────
extension BillingCycleExt on String {
  String get cycleLabel {
    switch (toUpperCase()) {
      case 'MONTHLY':
        return '/mo';
      case 'YEARLY':
        return '/yr';
      case 'WEEKLY':
        return '/wk';
      default:
        return '';
    }
  }

  String get cycleFullLabel {
    switch (toUpperCase()) {
      case 'MONTHLY':
        return 'Monthly';
      case 'YEARLY':
        return 'Yearly';
      case 'WEEKLY':
        return 'Weekly';
      default:
        return this;
    }
  }
}
