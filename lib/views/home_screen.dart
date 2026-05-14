// ════════════════════════════════════════════════════════════════
//  home_screen.dart  –  Subcare Premium Main Screen
//
//  Layout:
//   • Custom animated bottom nav (4 tabs)
//   • Tab 0 – Dashboard  : summary hero card + spend stats + upcoming strip
//   • Tab 1 – Subscriptions: searchable filtered list + add FAB
//   • Tab 2 – Upcoming   : renewal timeline cards
//   • Tab 3 – Profile    : placeholder (extend later)
//
//  Uses AppTheme, HomeController, subscription_models
// ════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:subcare/controller/home_controller.dart';
import 'package:subcare/core/app_theme.dart';
import 'package:subcare/model/subscription_model.dart';
import 'package:subcare/views/ads/banner_widgets.dart';

// ── Category meta ─────────────────────────────────────────────
class _CatMeta {
  final IconData icon;
  final Color color;
  const _CatMeta(this.icon, this.color);
}

const Map<String, _CatMeta> _catMeta = {
  'Entertainment': _CatMeta(Icons.tv_rounded, Color(0xFFE040FB)),
  'Music': _CatMeta(Icons.music_note_rounded, Color(0xFF1DB954)),
  'Productivity': _CatMeta(Icons.bolt_rounded, Color(0xFFFFB84D)),
  'Development': _CatMeta(Icons.code_rounded, Color(0xFF1A7FE8)),
  'Storage': _CatMeta(Icons.cloud_rounded, Color(0xFF29B6F6)),
  'Design': _CatMeta(Icons.palette_rounded, Color(0xFFFF7043)),
  'Health': _CatMeta(Icons.favorite_rounded, Color(0xFFEF5350)),
  'Education': _CatMeta(Icons.school_rounded, Color(0xFF26A69A)),
  'Finance': _CatMeta(Icons.account_balance_rounded, Color(0xFF66BB6A)),
  'Other': _CatMeta(Icons.category_rounded, Color(0xFF78909C)),
};

_CatMeta _meta(String cat) =>
    _catMeta[cat] ?? const _CatMeta(Icons.circle_rounded, Color(0xFF78909C));

// ══════════════════════════════════════════════════════════════
//  HOME SCREEN
// ══════════════════════════════════════════════════════════════
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final HomeController _c;
  late final AnimationController _entryCtrl;
  late final AnimationController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _c = Get.put(HomeController());

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _tabCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    )..value = 1.0;
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _onTabTap(HomeTab tab) async {
    if (_c.activeTab.value == tab) return;
    await _tabCtrl.reverse();
    _c.goTo(tab);
    _tabCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

    return Scaffold(
      backgroundColor: AppTheme.bgDeep,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: FadeTransition(
              opacity: CurvedAnimation(
                parent: _entryCtrl,
                curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
              ),
              child: Column(
                children: [
                  _buildTopBar(),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _tabCtrl,
                      builder: (_, child) => FadeTransition(
                        opacity: CurvedAnimation(
                          parent: _tabCtrl,
                          curve: Curves.easeOut,
                        ),
                        child: child,
                      ),
                      child: Obx(() {
                        switch (_c.activeTab.value) {
                          case HomeTab.dashboard:
                            return _DashboardTab(c: _c);
                          case HomeTab.subscriptions:
                            return _SubscriptionsTab(c: _c);
                          case HomeTab.upcoming:
                            return _UpcomingTab(c: _c);
                          case HomeTab.profile:
                            return _ProfileTab(c: _c);
                        }
                      }),
                    ),
                  ),
              // const BannerAdWidget(),
             //  SizedBox(height: 60), // space for bottom nav
                ],

              ),
            ),
          ),
          // Bottom nav overlay
          Positioned(bottom: 0, left: 0, right: 0, child: _buildBottomNav()),
        ],
      ),
      floatingActionButton: Obx(
        () => _c.activeTab.value == HomeTab.subscriptions
            ? _buildFAB()
            : const SizedBox.shrink(),
      ),
    );
  }

  // ── Background orb ────────────────────────────────────────────
  Widget _buildBackground() {
    return Positioned(
      top: -120,
      right: -80,
      child: Container(
        width: 320,
        height: 320,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [AppTheme.blue.withOpacity(0.10), Colors.transparent],
          ),
        ),
      ),
    );
  }

  // ── Top bar ──────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Obx(() {
      final titles = {
        HomeTab.dashboard: 'Dashboard',
        HomeTab.subscriptions: 'My Subscriptions',
        HomeTab.upcoming: 'Upcoming Renewals',
        HomeTab.profile: 'Profile',
      };
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titles[_c.activeTab.value]!, style: AppTheme.headingLarge),
                if (_c.activeTab.value == HomeTab.dashboard)
                  Text(
                    _greeting(),
                    style: AppTheme.bodyMedium.copyWith(fontSize: 12.5),
                  ),
              ],
            ),
            const Spacer(),
            // Avatar
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: AppTheme.brandGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.blue.withOpacity(0.3),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Center(
                child: Obx(() {
                  final u = _c.userProfile.value;
                  final name = (u as dynamic)?.name?.toString() ?? '';
                  return Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      );
    });
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning ☀️';
    if (h < 17) return 'Good afternoon 👋';
    return 'Good evening 🌙';
  }

  // ── Bottom nav ────────────────────────────────────────────────
  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(
                  HomeTab.dashboard,
                  Icons.grid_view_rounded,
                  Icons.grid_view_outlined,
                  'Home',
                ),
                _navItem(
                  HomeTab.subscriptions,
                  Icons.credit_card_rounded,
                  Icons.credit_card_outlined,
                  'Subs',
                ),
                _navItem(
                  HomeTab.upcoming,
                  Icons.event_rounded,
                  Icons.event_outlined,
                  'Upcoming',
                ),
                _navItem(
                  HomeTab.profile,
                  Icons.person_rounded,
                  Icons.person_outline_rounded,
                  'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    HomeTab tab,
    IconData active,
    IconData inactive,
    String label,
  ) {
    final isActive = _c.activeTab.value == tab;
    return GestureDetector(
      onTap: () => _onTabTap(tab),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.blue.withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isActive
                  ? ShaderMask(
                      shaderCallback: (b) =>
                          AppTheme.brandGradient.createShader(b),
                      child: Icon(
                        active,
                        size: 22,
                        color: Colors.white,
                        key: ValueKey('a$tab'),
                      ),
                    )
                  : Icon(
                      inactive,
                      size: 22,
                      color: AppTheme.textHint,
                      key: ValueKey('i$tab'),
                    ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppTheme.blue : AppTheme.textHint,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }

  // ── FAB ───────────────────────────────────────────────────────
  Widget _buildFAB() {
    return GestureDetector(
      onTap: () => _showAddSheet(),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: AppTheme.brandGradient,
          shape: BoxShape.circle,
          boxShadow: AppTheme.buttonShadow,
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
      ),
    );
  }

  void _showAddSheet() {
    Get.bottomSheet(
      _AddSubscriptionSheet(c: _c),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  TAB 0 – DASHBOARD
// ══════════════════════════════════════════════════════════════
class _DashboardTab extends StatelessWidget {
  final HomeController c;
  const _DashboardTab({required this.c});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppTheme.blue,
      backgroundColor: AppTheme.bgCard,
      onRefresh: c.refresh,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryHero(),
            const SizedBox(height: 24),
            _buildStatRow(),
            const SizedBox(height: 28),
            _buildSectionHeader(
              'Upcoming Renewals',
              onSeeAll: () {
                c.goTo(HomeTab.upcoming);
              },
            ),
            const SizedBox(height: 14),
            _buildUpcomingStrip(),
            const SizedBox(height: 28),
            _buildSectionHeader(
              'Active Subscriptions',
              onSeeAll: () {
                c.goTo(HomeTab.subscriptions);
              },
            ),
            const SizedBox(height: 14),
            _buildActiveList(),

                const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  // ── Summary hero card ────────────────────────────────────────
  Widget _buildSummaryHero() {
    return Obx(() {
      if (c.isSummaryLoading.value && c.summary.value == null) {
        return _shimmerBox(height: 160);
      }
      final s = c.summary.value;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0E2454), Color(0xFF06151F)],
          ),
          border: Border.all(color: AppTheme.borderGlow, width: 1),
          boxShadow: AppTheme.glowShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.blue.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.blue.withOpacity(0.3)),
                  ),
                  child: const Text(
                    'Monthly Spend',
                    style: TextStyle(
                      color: AppTheme.blueLight,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                _trendBadge(),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              s != null ? '₹${s.monthlySpend.toStringAsFixed(2)}' : '--',
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -1.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              s != null ? '₹${s.yearlySpend.toStringAsFixed(0)} per year' : '',
              style: AppTheme.bodyMedium.copyWith(fontSize: 12.5),
            ),
            const SizedBox(height: 20),
            // Progress bar
            Stack(
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: 0.65,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      gradient: AppTheme.brandGradient,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              s != null
                  ? '${s.activeSubscriptions} active · '
                        '${s.upcomingRenewalsCount} renewing soon'
                  : '',
              style: AppTheme.caption,
            ),
          ],
        ),
      );
    });
  }

  Widget _trendBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.teal.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.teal.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.trending_up_rounded, size: 13, color: AppTheme.teal),
          SizedBox(width: 3),
          Text(
            'Active',
            style: TextStyle(
              color: AppTheme.teal,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ── Stat row ─────────────────────────────────────────────────
  Widget _buildStatRow() {
    return Obx(() {
      final s = c.summary.value;
      return Row(
        children: [
          Expanded(
            child: _statCard(
              label: 'Active',
              value: s != null ? '${s.activeSubscriptions}' : '--',
              icon: Icons.check_circle_outline_rounded,
              color: AppTheme.teal,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statCard(
              label: 'Cancelled',
              value: s != null ? '${s.cancelledSubscriptions}' : '--',
              icon: Icons.cancel_outlined,
              color: AppTheme.error,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statCard(
              label: 'Renewing',
              value: s != null ? '${s.upcomingRenewalsCount}' : '--',
              icon: Icons.event_rounded,
              color: AppTheme.warning,
            ),
          ),
        ],
      );
    });
  }

  Widget _statCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTheme.caption),
        ],
      ),
    );
  }

  // ── Upcoming strip ────────────────────────────────────────────
  Widget _buildUpcomingStrip() {
    return Obx(() {
      if (c.isUpcomingLoading.value && c.upcomingRenewals.isEmpty) {
        return SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, __) => _shimmerBox(width: 160, height: 110),
          ),
        );
      }
      if (c.upcomingRenewals.isEmpty) {
        return _emptyState(
          'No upcoming renewals',
          Icons.event_available_rounded,
        );
      }
      return SizedBox(
        height: 110,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: c.upcomingRenewals.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) => _upcomingCard(c.upcomingRenewals[i]),
        ),
      );
    });
  }

  Widget _upcomingCard(SubscriptionResponse sub) {
    final meta = _meta(sub.category);
    final daysLeft = sub.renewalDate != null
        ? DateTime.parse(sub.renewalDate!).difference(DateTime.now()).inDays
        : null;

    Color urgency = AppTheme.teal;
    if (daysLeft != null && daysLeft <= 3)
      urgency = AppTheme.error;
    else if (daysLeft != null && daysLeft <= 7)
      urgency = AppTheme.warning;

    return Container(
      width: 155,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: urgency.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: meta.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(meta.icon, size: 15, color: meta.color),
              ),
              const Spacer(),
              if (daysLeft != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: urgency.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${daysLeft}d',
                    style: TextStyle(
                      color: urgency,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sub.name,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '₹${sub.amount.toStringAsFixed(2)}${sub.billingCycle.cycleLabel}',
                style: AppTheme.caption.copyWith(
                  color: AppTheme.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Active list ───────────────────────────────────────────────
  Widget _buildActiveList() {
    return Obx(() {
      if (c.isSubsLoading.value && c.activeSubscriptions.isEmpty) {
        return Column(
          children: List.generate(
            3,
            (_) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _shimmerBox(height: 70),
            ),
          ),
        );
      }
      if (c.subsError.value.isNotEmpty) {
        return _emptyState(c.subsError.value, Icons.error_outline_rounded);
      }
      final list = c.activeSubscriptions.take(4).toList();
      if (list.isEmpty) {
        return _emptyState(
          'No active subscriptions',
          Icons.subscriptions_outlined,
        );
      }
      return Column(
        children: list
            .map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SubCard(sub: s, c: c),
              ),
            )
            .toList(),
      );
    });
  }
}

// ══════════════════════════════════════════════════════════════
//  TAB 1 – SUBSCRIPTIONS
// ══════════════════════════════════════════════════════════════
class _SubscriptionsTab extends StatelessWidget {
  final HomeController c;
  const _SubscriptionsTab({required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
          child: Column(
            children: [
              _buildSearchBar(),
              const SizedBox(height: 12),
              _buildFilterChips(),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Obx(() {
            if (c.isSubsLoading.value && c.subscriptions.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: List.generate(
                    5,
                    (_) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _shimmerBox(height: 70),
                    ),
                  ),
                ),
              );
            }
            if (c.subsError.value.isNotEmpty) {
              return _emptyState(
                c.subsError.value,
                Icons.error_outline_rounded,
              );
            }
            final list = c.filteredSubscriptions;
            if (list.isEmpty) {
              return _emptyState(
                'No subscriptions found',
                Icons.search_off_rounded,
              );
            }
            return RefreshIndicator(
              color: AppTheme.blue,
              backgroundColor: AppTheme.bgCard,
              onRefresh: c.refresh,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
                physics: const BouncingScrollPhysics(),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _SubCard(sub: list[i], c: c),
              ),
            );
          }),
        ),

            const BannerAdWidget(),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 14),
            child: Icon(
              Icons.search_rounded,
              color: AppTheme.textHint,
              size: 19,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              onChanged: (v) => c.searchQuery.value = v,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
              cursorColor: AppTheme.blue,
              decoration: const InputDecoration(
                hintText: 'Search subscriptions...',
                hintStyle: TextStyle(color: AppTheme.textHint, fontSize: 14),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Obx(() {
      final statuses = ['ALL', 'ACTIVE', 'CANCELLED'];
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: statuses.map((s) {
            final active = c.filterStatus.value == s;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => c.filterStatus.value = s,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    gradient: active ? AppTheme.brandGradient : null,
                    color: active ? null : AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: active ? Colors.transparent : AppTheme.border,
                    ),
                  ),
                  child: Text(
                    s == 'ALL' ? 'All' : s.capitalizeFirst!,
                    style: TextStyle(
                      color: active ? Colors.white : AppTheme.textSecondary,
                      fontSize: 12.5,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }
}

// ══════════════════════════════════════════════════════════════
//  TAB 2 – UPCOMING
// ══════════════════════════════════════════════════════════════
class _UpcomingTab extends StatelessWidget {
  final HomeController c;
  const _UpcomingTab({required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (c.isUpcomingLoading.value && c.upcomingRenewals.isEmpty) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: List.generate(
              4,
              (_) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _shimmerBox(height: 86),
              ),
            ),
          ),
        );
      }
      if (c.upcomingRenewals.isEmpty) {
        return _emptyState(
          'No upcoming renewals in the next 7 days',
          Icons.event_available_rounded,
        );
      }
      return RefreshIndicator(
        color: AppTheme.blue,
        backgroundColor: AppTheme.bgCard,
        onRefresh: c.refresh,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
          physics: const BouncingScrollPhysics(),
          itemCount: c.upcomingRenewals.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _UpcomingCard(sub: c.upcomingRenewals[i]),
        ),
      );
    });
  }
}

class _UpcomingCard extends StatelessWidget {
  final SubscriptionResponse sub;
  const _UpcomingCard({required this.sub});

  @override
  Widget build(BuildContext context) {
    final meta = _meta(sub.category);
    final daysLeft = sub.renewalDate != null
        ? DateTime.parse(sub.renewalDate!).difference(DateTime.now()).inDays
        : null;

    Color urgency = AppTheme.teal;
    String urgencyLabel = 'On time';
    if (daysLeft != null && daysLeft <= 3) {
      urgency = AppTheme.error;
      urgencyLabel = 'Due soon';
    } else if (daysLeft != null && daysLeft <= 7) {
      urgency = AppTheme.warning;
      urgencyLabel = 'This week';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: meta.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(meta.icon, color: meta.color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sub.name,
                  style: AppTheme.labelLarge.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 3),
                Text(
                  sub.renewalDate != null
                      ? 'Renews ${_formatDate(sub.renewalDate!)}'
                      : '',
                  style: AppTheme.caption.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${sub.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: urgency.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (daysLeft != null)
                      Text(
                        '${daysLeft}d · ',
                        style: TextStyle(
                          color: urgency,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    Text(
                      urgencyLabel,
                      style: TextStyle(
                        color: urgency,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(String iso) {
    final d = DateTime.parse(iso);
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}';
  }
}

// ══════════════════════════════════════════════════════════════
//  TAB 3 – PROFILE (placeholder)
// ══════════════════════════════════════════════════════════════
class _ProfileTab extends StatelessWidget {
  final HomeController c;
  const _ProfileTab({required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (c.isProfileLoading.value && c.userProfile.value == null) {
        return const Center(
          child: CircularProgressIndicator(color: AppTheme.blue),
        );
      }
      if (c.profileError.value.isNotEmpty) {
        return _emptyState(c.profileError.value, Icons.error_outline_rounded);
      }
      final user = c.userProfile.value;
      if (user == null) {
        return _emptyState('Profile not found', Icons.person_off_rounded);
      }

      final dynamic u = user;
      final String name = u.name?.toString() ?? '';
      final String email = u.email?.toString() ?? '';
      final String phone = u.phone?.toString() ?? '';

      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppTheme.brandGradient,
                shape: BoxShape.circle,
                boxShadow: AppTheme.glowShadow,
              ),
              child: Center(
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 32,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              name.isNotEmpty ? name : 'User',
              style: AppTheme.headingMedium,
            ),
            const SizedBox(height: 6),
            if (email.isNotEmpty) ...[
              Text(email, style: AppTheme.bodyMedium.copyWith(fontSize: 13)),
              const SizedBox(height: 4),
            ],
            if (phone.isNotEmpty)
              Text(phone, style: AppTheme.bodyMedium.copyWith(fontSize: 13)),
            const SizedBox(height: 24),
            Text(
              'More settings coming soon',
              style: AppTheme.caption.copyWith(fontSize: 12),
            ),
            const SizedBox(height: 32),
            // Logout button
            GestureDetector(
              onTap: () => c.logout(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.error.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.logout_rounded, color: AppTheme.error, size: 18),
                    const SizedBox(width: 8),
                    const Text(
                      'Logout',
                      style: TextStyle(
                        color: AppTheme.error,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ══════════════════════════════════════════════════════════════
//  SUBSCRIPTION CARD (shared)
// ══════════════════════════════════════════════════════════════
class _SubCard extends StatelessWidget {
  final SubscriptionResponse sub;
  final HomeController c;
  const _SubCard({required this.sub, required this.c});

  @override
  Widget build(BuildContext context) {
    final meta = _meta(sub.category);
    final isCancelled = sub.isCancelled;

    return Obx(() {
      final cancelling = c.isCancelling.value && c.cancellingId.value == sub.id;

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCancelled
                ? AppTheme.border.withOpacity(0.5)
                : AppTheme.border,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Opacity(
              opacity: isCancelled ? 0.45 : 1.0,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: meta.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(meta.icon, color: meta.color, size: 21),
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Opacity(
                opacity: isCancelled ? 0.6 : 1.0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sub.name,
                      style: AppTheme.labelLarge.copyWith(fontSize: 14.5),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        _pillChip(
                          sub.category,
                          meta.color.withOpacity(0.15),
                          meta.color,
                        ),
                        const SizedBox(width: 6),
                        _pillChip(
                          sub.billingCycle.cycleFullLabel,
                          AppTheme.bgCardLight,
                          AppTheme.textHint,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Amount + action
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${sub.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: isCancelled
                        ? AppTheme.textHint
                        : AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    decoration: isCancelled
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 6),
                if (!isCancelled)
                  GestureDetector(
                    onTap: cancelling
                        ? null
                        : () => c.cancelSubscription(sub.id, sub.name),
                    child: cancelling
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(
                                AppTheme.error,
                              ),
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.error.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                color: AppTheme.error,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.border,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Text(
                      'Cancelled',
                      style: TextStyle(
                        color: AppTheme.textHint,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _pillChip(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  ADD SUBSCRIPTION BOTTOM SHEET
// ══════════════════════════════════════════════════════════════
class _AddSubscriptionSheet extends StatelessWidget {
  final HomeController c;
  const _AddSubscriptionSheet({required this.c});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + bottom),
      decoration: const BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Add Subscription', style: AppTheme.headingMedium),
          const SizedBox(height: 4),
          Text(
            'Track a new recurring subscription',
            style: AppTheme.bodyMedium.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 20),

          // Name
          _sheetField(
            c.nameCtrl,
            'Subscription name',
            Icons.label_outline_rounded,
          ),
          const SizedBox(height: 12),

          // Amount + Currency row
          Row(
            children: [
              Expanded(
                flex: 3,
                child: _sheetField(
                  c.amountCtrl,
                  'Amount',
                  Icons.currency_rupee_rounded,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Category + Billing row
          Row(
            children: [
              Expanded(
                child: Obx(
                  () => _sheetDropdown(
                    value: c.selectedCategory.value,
                    items: HomeController.categories,
                    onChanged: (v) => c.selectedCategory.value = v!,
                    label: 'Category',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Obx(
                  () => _sheetDropdown(
                    value: c.selectedBillingCycle.value,
                    items: HomeController.billingCycles,
                    onChanged: (v) => c.selectedBillingCycle.value = v!,
                    label: 'Cycle',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Date selection
          _buildDateField(context),
          const SizedBox(height: 20),

          // Submit
          Obx(
            () => GestureDetector(
              onTap: c.isCreating.value ? null : c.createSubscription,
              child: Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  gradient: c.isCreating.value ? null : AppTheme.buttonGradient,
                  color: c.isCreating.value ? AppTheme.bgCardLight : null,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: c.isCreating.value ? [] : AppTheme.buttonShadow,
                ),
                child: Center(
                  child: c.isCreating.value
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text(
                          'Add Subscription',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15.5,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: c.selectedStartDate.value,
          firstDate: DateTime.now().subtract(const Duration(days: 365)),
          lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
        );
        if (date != null) {
          c.selectedStartDate.value = date;
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        decoration: BoxDecoration(
          color: AppTheme.bgCardLight,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 18,
              color: AppTheme.textHint,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Obx(
                () => Text(
                  c.selectedStartDate.value.toIso8601String().split('T').first,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheetField(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCardLight,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 14),
            child: Icon(icon, size: 18, color: AppTheme.textHint),
          ),
          Expanded(
            child: TextField(
              controller: ctrl,
              keyboardType: keyboardType,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
              cursorColor: AppTheme.blue,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  color: AppTheme.textHint,
                  fontSize: 14,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sheetDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.bgCardLight,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppTheme.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppTheme.bgCard,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13.5),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppTheme.textHint,
            size: 18,
          ),
          items: items
              .map((i) => DropdownMenuItem(value: i, child: Text(i)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  SHARED HELPERS
// ══════════════════════════════════════════════════════════════
Widget _shimmerBox({double? width, required double height}) {
  return Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppTheme.bgCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppTheme.border),
    ),
  );
}

Widget _emptyState(String msg, IconData icon) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.border),
            ),
            child: Icon(icon, color: AppTheme.textHint, size: 28),
          ),
          const SizedBox(height: 14),
          Text(
            msg,
            style: AppTheme.bodyMedium.copyWith(fontSize: 13.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

Widget _buildSectionHeader(String title, {VoidCallback? onSeeAll}) {
  return Row(
    children: [
      Text(title, style: AppTheme.labelLarge.copyWith(fontSize: 16)),
      const Spacer(),
      if (onSeeAll != null)
        GestureDetector(
          onTap: onSeeAll,
          child: const Text(
            'See all',
            style: TextStyle(
              color: AppTheme.blue,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
    ],
  );
}
