

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subcare/model/subscription_model.dart';



// ── Bottom nav tab indices ─────────────────────────────────────
enum HomeTab { dashboard, subscriptions, upcoming, profile }

class HomeController extends GetxController {
  static HomeController get to => Get.find();

  // ── Navigation ───────────────────────────────────────────────
  final Rx<HomeTab> activeTab = HomeTab.dashboard.obs;
  void goTo(HomeTab tab) => activeTab.value = tab;

  // ── Summary state ─────────────────────────────────────────────
  final Rx<SubscriptionSummaryResponse?> summary =
      Rx<SubscriptionSummaryResponse?>(null);
  final RxBool isSummaryLoading = false.obs;
  final RxString summaryError   = ''.obs;

  // ── All subscriptions ─────────────────────────────────────────
  final RxList<SubscriptionResponse> subscriptions =
      <SubscriptionResponse>[].obs;
  final RxBool isSubsLoading = false.obs;
  final RxString subsError   = ''.obs;

  // ── Upcoming renewals ─────────────────────────────────────────
  final RxList<SubscriptionResponse> upcomingRenewals =
      <SubscriptionResponse>[].obs;
  final RxBool isUpcomingLoading = false.obs;
  final RxString upcomingError   = ''.obs;

  // ── Cancel state ──────────────────────────────────────────────
  final RxBool isCancelling     = false.obs;
  final RxInt  cancellingId     = (-1).obs;

  // ── Add subscription form ─────────────────────────────────────
  final RxBool isCreating       = false.obs;

  // Form controllers (used by AddSubscriptionSheet)
  final TextEditingController nameCtrl        = TextEditingController();
  final TextEditingController amountCtrl      = TextEditingController();
  final TextEditingController descCtrl        = TextEditingController();
  final TextEditingController websiteCtrl     = TextEditingController();

  final RxString selectedCategory    = 'Entertainment'.obs;
  final RxString selectedCurrency    = 'USD'.obs;
  final RxString selectedBillingCycle = 'MONTHLY'.obs;
  final Rx<DateTime> selectedStartDate = DateTime.now().obs;

  // ── Filter / search ───────────────────────────────────────────
  final RxString searchQuery      = ''.obs;
  final RxString filterStatus     = 'ALL'.obs;   // ALL | ACTIVE | CANCELLED
  final RxString filterCategory   = 'ALL'.obs;
  final RxString sortBy           = 'NAME'.obs;  // NAME | AMOUNT | DATE

  // ── Computed filtered list ────────────────────────────────────
  List<SubscriptionResponse> get filteredSubscriptions {
    var list = subscriptions.toList();

    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      list = list
          .where((s) =>
              s.name.toLowerCase().contains(q) ||
              s.category.toLowerCase().contains(q))
          .toList();
    }

    if (filterStatus.value != 'ALL') {
      list = list.where((s) => s.status == filterStatus.value).toList();
    }

    if (filterCategory.value != 'ALL') {
      list = list
          .where((s) => s.category == filterCategory.value)
          .toList();
    }

    switch (sortBy.value) {
      case 'AMOUNT':
        list.sort((a, b) => b.amount.compareTo(a.amount));
        break;
      case 'DATE':
        list.sort((a, b) => b.startDate.compareTo(a.startDate));
        break;
      default:
        list.sort((a, b) => a.name.compareTo(b.name));
    }

    return list;
  }

  // ── Unique category list for filter chips ─────────────────────
  List<String> get availableCategories {
    final cats = subscriptions.map((s) => s.category).toSet().toList();
    cats.sort();
    return cats;
  }

  // ── Active vs cancelled split ─────────────────────────────────
  List<SubscriptionResponse> get activeSubscriptions =>
      subscriptions.where((s) => s.isActive).toList();

  // ── Lifecycle ─────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }

  // ── Fetch everything at once ──────────────────────────────────
  Future<void> fetchAll() async {
    await Future.wait([
      fetchSummary(),
      fetchSubscriptions(),
      fetchUpcoming(),
    ]);
  }

  Future<void> refresh() => fetchAll();

  // ── GET /api/subscription/summary ─────────────────────────────
  Future<void> fetchSummary() async {
    try {
      isSummaryLoading.value = true;
      summaryError.value = '';

      // TODO: replace with your Dio call
      // final res = await _dio.get('/api/subscription/summary');
      // final apiResp = ApiResponse<SubscriptionSummaryResponse>.fromJson(
      //   res.data,
      //   (d) => SubscriptionSummaryResponse.fromJson(d),
      // );
      // summary.value = apiResp.data;

      // ── Mock until API is connected ───────────────────────────
      await Future.delayed(const Duration(milliseconds: 600));
      summary.value = const SubscriptionSummaryResponse(
        totalSubscriptions: 8,
        activeSubscriptions: 6,
        cancelledSubscriptions: 2,
        totalMonthlySpend: 94.97,
        totalYearlySpend: 1139.64,
        mostExpensiveCategory: 'Entertainment',
        upcomingRenewalsCount: 3,
      );
    } catch (e) {
      summaryError.value = e.toString();
    } finally {
      isSummaryLoading.value = false;
    }
  }

  // ── GET /api/subscription ─────────────────────────────────────
  Future<void> fetchSubscriptions() async {
    try {
      isSubsLoading.value = true;
      subsError.value = '';

      // TODO: replace with your Dio call
      // final res = await _dio.get('/api/subscription');
      // final apiResp = ApiResponse<List<SubscriptionResponse>>.fromJson(
      //   res.data,
      //   (d) => (d as List).map((e) => SubscriptionResponse.fromJson(e)).toList(),
      // );
      // subscriptions.assignAll(apiResp.data ?? []);

      // ── Mock data ─────────────────────────────────────────────
      await Future.delayed(const Duration(milliseconds: 800));
      subscriptions.assignAll([
        const SubscriptionResponse(id: 1, name: 'Netflix', category: 'Entertainment', amount: 15.99, currency: 'USD', billingCycle: 'MONTHLY', startDate: '2024-01-01', nextRenewalDate: '2025-06-01', status: 'ACTIVE'),
        const SubscriptionResponse(id: 2, name: 'Spotify', category: 'Music', amount: 9.99, currency: 'USD', billingCycle: 'MONTHLY', startDate: '2024-02-10', nextRenewalDate: '2025-06-10', status: 'ACTIVE'),
        const SubscriptionResponse(id: 3, name: 'Adobe CC', category: 'Productivity', amount: 54.99, currency: 'USD', billingCycle: 'MONTHLY', startDate: '2024-03-05', nextRenewalDate: '2025-06-05', status: 'ACTIVE'),
        const SubscriptionResponse(id: 4, name: 'GitHub Pro', category: 'Development', amount: 4.00, currency: 'USD', billingCycle: 'MONTHLY', startDate: '2024-01-20', nextRenewalDate: '2025-06-20', status: 'ACTIVE'),
        const SubscriptionResponse(id: 5, name: 'iCloud+', category: 'Storage', amount: 2.99, currency: 'USD', billingCycle: 'MONTHLY', startDate: '2024-04-01', nextRenewalDate: '2025-06-01', status: 'ACTIVE'),
        const SubscriptionResponse(id: 6, name: 'YouTube Premium', category: 'Entertainment', amount: 13.99, currency: 'USD', billingCycle: 'MONTHLY', startDate: '2024-05-15', nextRenewalDate: '2025-06-15', status: 'ACTIVE'),
        const SubscriptionResponse(id: 7, name: 'Notion', category: 'Productivity', amount: 8.00, currency: 'USD', billingCycle: 'MONTHLY', startDate: '2024-01-01', nextRenewalDate: null, status: 'CANCELLED'),
        const SubscriptionResponse(id: 8, name: 'Figma', category: 'Design', amount: 12.00, currency: 'USD', billingCycle: 'MONTHLY', startDate: '2024-02-01', nextRenewalDate: null, status: 'CANCELLED'),
      ]);
    } catch (e) {
      subsError.value = e.toString();
    } finally {
      isSubsLoading.value = false;
    }
  }

  // ── GET /api/subscription/upcoming ────────────────────────────
  Future<void> fetchUpcoming() async {
    try {
      isUpcomingLoading.value = true;
      upcomingError.value = '';

      // TODO: replace with your Dio call
      // final res = await _dio.get('/api/subscription/upcoming');
      // final apiResp = ApiResponse<List<SubscriptionResponse>>.fromJson(...)
      // upcomingRenewals.assignAll(apiResp.data ?? []);

      await Future.delayed(const Duration(milliseconds: 700));
      upcomingRenewals.assignAll([
        const SubscriptionResponse(id: 1, name: 'Netflix', category: 'Entertainment', amount: 15.99, currency: 'USD', billingCycle: 'MONTHLY', startDate: '2024-01-01', nextRenewalDate: '2025-05-12', status: 'ACTIVE'),
        const SubscriptionResponse(id: 5, name: 'iCloud+', category: 'Storage', amount: 2.99, currency: 'USD', billingCycle: 'MONTHLY', startDate: '2024-04-01', nextRenewalDate: '2025-05-14', status: 'ACTIVE'),
        const SubscriptionResponse(id: 4, name: 'GitHub Pro', category: 'Development', amount: 4.00, currency: 'USD', billingCycle: 'MONTHLY', startDate: '2024-01-20', nextRenewalDate: '2025-05-16', status: 'ACTIVE'),
      ]);
    } catch (e) {
      upcomingError.value = e.toString();
    } finally {
      isUpcomingLoading.value = false;
    }
  }

  // ── POST /api/subscription ────────────────────────────────────
  Future<void> createSubscription() async {
    if (nameCtrl.text.trim().isEmpty || amountCtrl.text.trim().isEmpty) {
      Get.snackbar('Missing fields', 'Name and amount are required',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    try {
      isCreating.value = true;

      final dto = CreateSubscriptionDto(
        name: nameCtrl.text.trim(),
        category: selectedCategory.value,
        amount: double.parse(amountCtrl.text.trim()),
        currency: selectedCurrency.value,
        billingCycle: selectedBillingCycle.value,
        startDate: selectedStartDate.value.toIso8601String().split('T').first,
        description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
        websiteUrl: websiteCtrl.text.trim().isEmpty ? null : websiteCtrl.text.trim(),
      );

      // TODO: replace with your Dio call
      // await _dio.post('/api/subscription', data: dto.toJson());
      await Future.delayed(const Duration(milliseconds: 800));

      _clearAddForm();
      Get.back(); // close bottom sheet
      await fetchAll();

      Get.snackbar(
        '✓ Subscription added',
        '${dto.name} has been added successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF2ECFB8).withOpacity(0.9),
        colorText: Colors.white,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isCreating.value = false;
    }
  }

  // ── PATCH /api/subscription/{id}/cancel ───────────────────────
  Future<void> cancelSubscription(int id, String name) async {
    final confirmed = await Get.dialog<bool>(
      _CancelDialog(name: name),
    );
    if (confirmed != true) return;

    try {
      isCancelling.value = true;
      cancellingId.value = id;

      // TODO: replace with your Dio call
      // await _dio.patch('/api/subscription/$id/cancel');
      await Future.delayed(const Duration(milliseconds: 600));

      // Optimistic update
      final idx = subscriptions.indexWhere((s) => s.id == id);
      if (idx != -1) {
        final old = subscriptions[idx];
        subscriptions[idx] = SubscriptionResponse(
          id: old.id, name: old.name, category: old.category,
          amount: old.amount, currency: old.currency,
          billingCycle: old.billingCycle, startDate: old.startDate,
          status: 'CANCELLED',
        );
        subscriptions.refresh();
      }
      await fetchSummary();

      Get.snackbar(
        'Subscription cancelled',
        '$name has been cancelled',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF4E6A).withOpacity(0.85),
        colorText: Colors.white,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isCancelling.value = false;
      cancellingId.value = -1;
    }
  }

  void _clearAddForm() {
    nameCtrl.clear();
    amountCtrl.clear();
    descCtrl.clear();
    websiteCtrl.clear();
    selectedCategory.value    = 'Entertainment';
    selectedCurrency.value    = 'USD';
    selectedBillingCycle.value = 'MONTHLY';
    selectedStartDate.value   = DateTime.now();
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    amountCtrl.dispose();
    descCtrl.dispose();
    websiteCtrl.dispose();
    super.onClose();
  }

  // ── Available category / currency options ──────────────────────
  static const List<String> categories = [
    'Entertainment', 'Music', 'Productivity', 'Development',
    'Storage', 'Design', 'Health', 'Education', 'Finance', 'Other',
  ];

  static const List<String> currencies = [
    'USD', 'EUR', 'GBP', 'INR', 'CAD', 'AUD',
  ];

  static const List<String> billingCycles = [
    'MONTHLY', 'YEARLY', 'WEEKLY',
  ];
}

// ── Cancel confirmation dialog ────────────────────────────────
class _CancelDialog extends StatelessWidget {
  final String name;
  const _CancelDialog({required this.name});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF0D1628),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFFF4E6A).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cancel_outlined,
                  color: Color(0xFFFF4E6A), size: 28),
            ),
            const SizedBox(height: 16),
            const Text('Cancel Subscription',
                style: TextStyle(color: Colors.white, fontSize: 18,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Are you sure you want to cancel $name? '
                'This action cannot be undone.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFB0BDD4), fontSize: 13.5)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Get.back(result: false),
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFF111D34),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF1E2E4A)),
                      ),
                      child: const Center(
                        child: Text('Keep it',
                            style: TextStyle(color: Colors.white,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => Get.back(result: true),
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF4E6A).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: const Color(0xFFFF4E6A).withOpacity(0.4)),
                      ),
                      child: const Center(
                        child: Text('Cancel it',
                            style: TextStyle(color: Color(0xFFFF4E6A),
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}