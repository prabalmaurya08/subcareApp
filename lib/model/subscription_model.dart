
class ApiResponse<T> {
  final bool status;
  final String message;
  final T? data;

  const ApiResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromData,
  ) {
    return ApiResponse<T>(
      status: json['status'] as bool,
      message: json['message'] as String,
      data: json['data'] != null && fromData != null
          ? fromData(json['data'])
          : null,
    );
  }
}


class CreateSubscriptionDto {
  final String name;
  final String category;
  final double amount;
  final String currency;
  final String billingCycle;     // MONTHLY | YEARLY | WEEKLY
  final String startDate;        // ISO-8601 e.g. "2025-01-15"
  final String? description;
  final String? websiteUrl;
  final String? logoUrl;

  const CreateSubscriptionDto({
    required this.name,
    required this.category,
    required this.amount,
    required this.currency,
    required this.billingCycle,
    required this.startDate,
    this.description,
    this.websiteUrl,
    this.logoUrl,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'amount': amount,
        'currency': currency,
        'billingCycle': billingCycle,
        'startDate': startDate,
        if (description != null) 'description': description,
        if (websiteUrl != null) 'websiteUrl': websiteUrl,
        if (logoUrl != null) 'logoUrl': logoUrl,
      };
}

// ── GET /api/subscription  &  /upcoming ────────────────────────
class SubscriptionResponse {
  final int id;
  final String name;
  final String category;
  final double amount;
  final String currency;
  final String billingCycle;
  final String startDate;
  final String? nextRenewalDate;
  final String status;          // ACTIVE | CANCELLED | EXPIRED
  final String? description;
  final String? websiteUrl;
  final String? logoUrl;

  const SubscriptionResponse({
    required this.id,
    required this.name,
    required this.category,
    required this.amount,
    required this.currency,
    required this.billingCycle,
    required this.startDate,
    this.nextRenewalDate,
    required this.status,
    this.description,
    this.websiteUrl,
    this.logoUrl,
  });

  factory SubscriptionResponse.fromJson(Map<String, dynamic> json) =>
      SubscriptionResponse(
        id: json['id'] as int,
        name: json['name'] as String,
        category: json['category'] as String,
        amount: (json['amount'] as num).toDouble(),
        currency: json['currency'] as String,
        billingCycle: json['billingCycle'] as String,
        startDate: json['startDate'] as String,
        nextRenewalDate: json['nextRenewalDate'] as String?,
        status: json['status'] as String,
        description: json['description'] as String?,
        websiteUrl: json['websiteUrl'] as String?,
        logoUrl: json['logoUrl'] as String?,
      );

  bool get isActive    => status == 'ACTIVE';
  bool get isCancelled => status == 'CANCELLED';

  // Normalised monthly cost for display
  double get monthlyEquivalent {
    switch (billingCycle.toUpperCase()) {
      case 'YEARLY':  return amount / 12;
      case 'WEEKLY':  return amount * 4.33;
      default:        return amount;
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
  final int upcomingRenewalsCount;   // renewals in next 7 days

  const SubscriptionSummaryResponse({
    required this.totalSubscriptions,
    required this.activeSubscriptions,
    required this.cancelledSubscriptions,
    required this.totalMonthlySpend,
    required this.totalYearlySpend,
    required this.mostExpensiveCategory,
    required this.upcomingRenewalsCount,
  });

  factory SubscriptionSummaryResponse.fromJson(Map<String, dynamic> json) =>
      SubscriptionSummaryResponse(
        totalSubscriptions:     json['totalSubscriptions']     as int,
        activeSubscriptions:    json['activeSubscriptions']    as int,
        cancelledSubscriptions: json['cancelledSubscriptions'] as int,
        totalMonthlySpend:      (json['totalMonthlySpend']     as num).toDouble(),
        totalYearlySpend:       (json['totalYearlySpend']      as num).toDouble(),
        mostExpensiveCategory:  json['mostExpensiveCategory']  as String,
        upcomingRenewalsCount:  json['upcomingRenewalsCount']  as int,
      );

  // Aliases used by the UI
  double get monthlySpend => totalMonthlySpend;
  double get yearlySpend  => totalYearlySpend;
}

// ── Billing cycle helpers ──────────────────────────────────────
extension BillingCycleExt on String {
  String get cycleLabel {
    switch (toUpperCase()) {
      case 'MONTHLY': return '/mo';
      case 'YEARLY':  return '/yr';
      case 'WEEKLY':  return '/wk';
      default:        return '';
    }
  }

  String get cycleFullLabel {
    switch (toUpperCase()) {
      case 'MONTHLY': return 'Monthly';
      case 'YEARLY':  return 'Yearly';
      case 'WEEKLY':  return 'Weekly';
      default:        return this;
    }
  }
}