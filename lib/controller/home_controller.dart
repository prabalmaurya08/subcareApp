import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subcare/core/app_strings.dart';

import 'package:subcare/model/user_model.dart';
import 'package:subcare/model/subscription_model.dart';
import 'package:subcare/views/auth/auth_screen.dart';

// ── Bottom nav tab indices ─────────────────────────────────────
enum HomeTab { dashboard, subscriptions, upcoming, profile }

class HomeController extends GetxController {
  static HomeController get to => Get.find();

  // ── Navigation ───────────────────────────────────────────────
  final Rx<HomeTab> activeTab = HomeTab.dashboard.obs;
  void goTo(HomeTab tab) => activeTab.value = tab;

  // ── Profile state ─────────────────────────────────────────────
  final Rx<UserModel?> userProfile = Rx<UserModel?>(null);
  final RxBool isProfileLoading = false.obs;
  final RxString profileError = ''.obs;

  // ── Summary state ─────────────────────────────────────────────
  final Rx<SubscriptionSummaryResponse?> summary =
      Rx<SubscriptionSummaryResponse?>(null);
  final RxBool isSummaryLoading = false.obs;
  final RxString summaryError = ''.obs;

  // ── All subscriptions ─────────────────────────────────────────
  final RxList<SubscriptionResponse> subscriptions =
      <SubscriptionResponse>[].obs;
  final RxBool isSubsLoading = false.obs;
  final RxString subsError = ''.obs;

  // ── Upcoming renewals ─────────────────────────────────────────
  final RxList<SubscriptionResponse> upcomingRenewals =
      <SubscriptionResponse>[].obs;
  final RxBool isUpcomingLoading = false.obs;
  final RxString upcomingError = ''.obs;

  // ── Cancel state ──────────────────────────────────────────────
  final RxBool isCancelling = false.obs;
  final RxInt cancellingId = (-1).obs;

  // ── Add subscription form ─────────────────────────────────────
  final RxBool isCreating = false.obs;

  // Form controllers (used by AddSubscriptionSheet)
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController amountCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();
  final TextEditingController websiteCtrl = TextEditingController();

  final RxString selectedCategory = 'Entertainment'.obs;
  final RxString selectedBillingCycle = 'MONTHLY'.obs;
  final Rx<DateTime> selectedStartDate = DateTime.now().obs;

  // ── Filter / search ───────────────────────────────────────────
  final RxString searchQuery = ''.obs;
  final RxString filterStatus = 'ALL'.obs; // ALL | ACTIVE | CANCELLED
  final RxString filterCategory = 'ALL'.obs;
  final RxString sortBy = 'NAME'.obs; // NAME | AMOUNT | DATE

  // ── Computed filtered list ────────────────────────────────────
  List<SubscriptionResponse> get filteredSubscriptions {
    var list = subscriptions.toList();

    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      list = list
          .where(
            (s) =>
                s.name.toLowerCase().contains(q) ||
                s.category.toLowerCase().contains(q),
          )
          .toList();
    }

    if (filterStatus.value != 'ALL') {
      list = list.where((s) => s.status == filterStatus.value).toList();
    }

    if (filterCategory.value != 'ALL') {
      list = list.where((s) => s.category == filterCategory.value).toList();
    }

    switch (sortBy.value) {
      case 'AMOUNT':
        list.sort((a, b) => b.amount.compareTo(a.amount));
        break;
      case 'DATE':
        list.sort(
          (a, b) => (b.renewalDate ?? '').compareTo(a.renewalDate ?? ''),
        );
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
      fetchProfile(),
      fetchSummary(),
      fetchSubscriptions(),
      fetchUpcoming(),
    ]);
  }

  Future<void> refresh() => fetchAll();

  // ── GET /api/user/profile ─────────────────────────────────────
  Future<void> fetchProfile() async {
    try {
      isProfileLoading.value = true;
      profileError.value = '';

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final url = Uri.parse(profileUrl);
      developer.log('Fetching profile from: $url', name: 'HomeController');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      developer.log(
        'Profile Response: ${response.statusCode} | Body: ${response.body}',
        name: 'HomeController',
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        final apiResp = ApiResponse<UserModel>.fromJson(
          jsonResponse,
          (data) => UserModel.fromJson(data as Map<String, dynamic>),
        );

        if (apiResp.status && apiResp.data != null) {
          userProfile.value = apiResp.data;
        } else {
          throw Exception(
            apiResp.message.isNotEmpty
                ? apiResp.message
                : 'Failed to fetch profile',
          );
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      developer.log(
        'Fetch Profile Error',
        name: 'HomeController',
        error: e,
        stackTrace: stackTrace,
      );
      profileError.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isProfileLoading.value = false;
    }
  }

  // ── GET /api/subscription/summary ─────────────────────────────
  Future<void> fetchSummary() async {
    try {
      isSummaryLoading.value = true;
      summaryError.value = '';

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      // Ensure summaryUrl is defined in core/app_strings.dart
      final url = Uri.parse(summaryUrl);

      developer.log('Fetching summary from: $url', name: 'HomeController');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      developer.log(
        'Summary Response: ${response.statusCode} | Body: ${response.body}',
        name: 'HomeController',
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        final apiResp = ApiResponse<SubscriptionSummaryResponse>.fromJson(
          jsonResponse,
          (data) => SubscriptionSummaryResponse.fromJson(
            data as Map<String, dynamic>,
          ),
        );

        if (apiResp.status && apiResp.data != null) {
          summary.value = apiResp.data;
        } else {
          throw Exception(
            apiResp.message.isNotEmpty
                ? apiResp.message
                : 'Failed to fetch summary',
          );
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      developer.log(
        'Fetch Summary Error',
        name: 'HomeController',
        error: e,
        stackTrace: stackTrace,
      );
      summaryError.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isSummaryLoading.value = false;
    }
  }

  // ── GET /api/subscription ─────────────────────────────────────
  Future<void> fetchSubscriptions() async {
    try {
      isSubsLoading.value = true;
      subsError.value = '';

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final url = Uri.parse(subscriptionsUrl);
      developer.log(
        'Fetching subscriptions from: $url',
        name: 'HomeController',
      );

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      developer.log(
        'Fetch Response: ${response.statusCode} | Body: ${response.body}',
        name: 'HomeController',
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        final apiResp = ApiResponse<List<SubscriptionResponse>>.fromJson(
          jsonResponse,
          (data) => (data as List)
              .map(
                (e) => SubscriptionResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        );

        if (apiResp.status && apiResp.data != null) {
          subscriptions.assignAll(apiResp.data!);
        } else {
          throw Exception(
            apiResp.message.isNotEmpty
                ? apiResp.message
                : 'Failed to fetch subscriptions',
          );
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      developer.log(
        'Fetch Error',
        name: 'HomeController',
        error: e,
        stackTrace: stackTrace,
      );
      subsError.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isSubsLoading.value = false;
    }
  }

  // ── GET /api/subscription/upcoming ────────────────────────────
  Future<void> fetchUpcoming() async {
    try {
      isUpcomingLoading.value = true;
      upcomingError.value = '';

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final url = Uri.parse(upcomingUrl);
      developer.log(
        'Fetching upcoming renewals from: $url',
        name: 'HomeController',
      );

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      developer.log(
        'Upcoming Response: ${response.statusCode} | Body: ${response.body}',
        name: 'HomeController',
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        final apiResp = ApiResponse<List<SubscriptionResponse>>.fromJson(
          jsonResponse,
          (data) => (data as List)
              .map(
                (e) => SubscriptionResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        );

        if (apiResp.status && apiResp.data != null) {
          upcomingRenewals.assignAll(apiResp.data!);
        } else {
          throw Exception(
            apiResp.message.isNotEmpty
                ? apiResp.message
                : 'Failed to fetch upcoming',
          );
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      developer.log(
        'Fetch Upcoming Error',
        name: 'HomeController',
        error: e,
        stackTrace: stackTrace,
      );
      upcomingError.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isUpcomingLoading.value = false;
    }
  }

  // ── POST /api/subscription ────────────────────────────────────
  Future<void> createSubscription() async {
    if (nameCtrl.text.trim().isEmpty || amountCtrl.text.trim().isEmpty) {
      Get.snackbar(
        'Missing fields',
        'Name and amount are required',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isCreating.value = true;

      final dto = CreateSubscriptionDto(
        name: nameCtrl.text.trim(),
        amount: double.parse(amountCtrl.text.trim()),
        billingCycle: selectedBillingCycle.value,
        renewalDate: selectedStartDate.value.toIso8601String().split('T').first,
        autoRenew: true,
      );

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final url = Uri.parse(subscriptionsUrl);
      developer.log(
        'Create Request: $url | Body: ${dto.toJson()}',
        name: 'HomeController',
      );

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(dto.toJson()),
      );

      developer.log(
        'Create Response: ${response.statusCode} | Body: ${response.body}',
        name: 'HomeController',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _clearAddForm();
        Get.back(); // close bottom sheet
        await fetchAll(); // Refetches all APIs dynamically to update the UI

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
      } else {
        final jsonResponse = jsonDecode(response.body);
        throw Exception(
          jsonResponse['message'] ?? 'Failed to create subscription',
        );
      }
    } catch (e, stackTrace) {
      developer.log(
        'Create Error',
        name: 'HomeController',
        error: e,
        stackTrace: stackTrace,
      );
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isCreating.value = false;
    }
  }

  // ── PATCH /api/subscription/{id}/cancel ───────────────────────
  Future<void> cancelSubscription(int id, String name) async {
    final confirmed = await Get.dialog<bool>(_CancelDialog(name: name));
    if (confirmed != true) return;

    try {
      isCancelling.value = true;
      cancellingId.value = id;

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final url = Uri.parse('$subscriptionsUrl/$id/cancel');
      developer.log('Cancel Request: $url', name: 'HomeController');

      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      developer.log(
        'Cancel Response: ${response.statusCode} | Body: ${response.body}',
        name: 'HomeController',
      );

      final jsonResponse = jsonDecode(response.body);

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          (jsonResponse['status'] == true ||
              jsonResponse['status'] == 'true')) {
        // Optimistic update
        final idx = subscriptions.indexWhere((s) => s.id == id);
        if (idx != -1) {
          final old = subscriptions[idx];
          subscriptions[idx] = SubscriptionResponse(
            id: old.id,
            name: old.name,
            amount: old.amount,
            billingCycle: old.billingCycle,
            status: 'CANCELLED',
            renewalDate: old.renewalDate,
            autoRenew: old.autoRenew,
            notes: old.notes,
            category: old.category,
            currency: old.currency,
          );
          subscriptions.refresh();
        }
        await fetchSummary();

        Get.snackbar(
          'Subscription cancelled',
          jsonResponse['message'] ?? '$name has been cancelled',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFF4E6A).withOpacity(0.85),
          colorText: Colors.white,
          borderRadius: 12,
          margin: const EdgeInsets.all(16),
        );
      } else {
        throw Exception(
          jsonResponse['message'] ?? 'Failed to cancel subscription',
        );
      }
    } catch (e, stackTrace) {
      developer.log(
        'Cancel Error',
        name: 'HomeController',
        error: e,
        stackTrace: stackTrace,
      );
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF4E6A).withOpacity(0.9),
        colorText: Colors.white,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isCancelling.value = false;
      cancellingId.value = -1;
    }
  }

  // ── LOGOUT ────────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');

      // Reset local states to prevent data leakage
      userProfile.value = null;
      summary.value = null;
      subscriptions.clear();
      upcomingRenewals.clear();
      activeTab.value = HomeTab.dashboard;

      // Route to Login screen
      Get.offAll(
        () => AuthScreen(),
      ); // Note: Replace with your exact route if different!
    } catch (e, stackTrace) {
      developer.log(
        'Logout Error',
        name: 'HomeController',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  void _clearAddForm() {
    nameCtrl.clear();
    amountCtrl.clear();
    descCtrl.clear();
    websiteCtrl.clear();
    selectedCategory.value = 'Entertainment';
    selectedBillingCycle.value = 'MONTHLY';
    selectedStartDate.value = DateTime.now();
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
    'Entertainment',
    'Music',
    'Productivity',
    'Development',
    'Storage',
    'Design',
    'Health',
    'Education',
    'Finance',
    'Other',
  ];

  static const List<String> billingCycles = ['MONTHLY', 'YEARLY', 'WEEKLY'];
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
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFFF4E6A).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cancel_outlined,
                color: Color(0xFFFF4E6A),
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Cancel Subscription',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Are you sure you want to cancel $name? '
              'This action cannot be undone.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFB0BDD4), fontSize: 13.5),
            ),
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
                        child: Text(
                          'Keep it',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
                          color: const Color(0xFFFF4E6A).withOpacity(0.4),
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          'Cancel it',
                          style: TextStyle(
                            color: Color(0xFFFF4E6A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
