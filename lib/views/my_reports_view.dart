import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/report_list_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../models/report_model.dart';
import '../routes/app_routes.dart';
import 'widgets/report_card.dart';

class MyReportsView extends StatefulWidget {
  final bool showBottomNav;

  const MyReportsView({super.key, this.showBottomNav = true});

  @override
  State<MyReportsView> createState() => _MyReportsViewState();
}

class _MyReportsViewState extends State<MyReportsView> {
  static const List<String> _filters = [
    'All',
    'Pending',
    'Verified',
    'In Progress',
    'Resolved',
  ];

  String _selectedFilter = 'All';
  int _currentNavIndex = 1; // 1 = Reports

  final ScrollController _scrollCtrl = ScrollController();

  ReportListController get _c => Get.find<ReportListController>();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) _c.loadMore();
  }

  /// Filter dibuat lokal agar controller tetap memuat semua status
  /// (controller yang sama dipakai tab Home untuk angka statistik).
  List<ReportModel> _filtered(List<ReportModel> all) {
    if (_selectedFilter == 'All') return all;
    return all
        .where((r) => r.status.toLowerCase() == _selectedFilter.toLowerCase())
        .toList();
  }

  Future<void> _openReportDetail(ReportModel report) async {
    await Get.toNamed(Routes.reportDetail, arguments: report.id);
    // Student bisa edit/hapus saat Pending, jadi muat ulang saat kembali.
    await _c.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Reports',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Track your campus facility reports',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Obx(
                      () => Text(
                        '${_c.reports.where((r) => r.status != ReportStatus.resolved).length} active',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Filter Status Chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = _selectedFilter == filter;
                  return ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedFilter = filter),
                    showCheckmark: false,
                    backgroundColor: AppColors.surface,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.background
                          : AppColors.textSecondary,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      fontSize: 13,
                    ),
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // 3. Daftar Active Reports & History Reports
            Expanded(
              child: Obx(() {
                final all = _c.reports.toList();
                final isLoading = _c.isLoading.value;
                final isLoadingMore = _c.isLoadingMore.value;
                final error = _c.errorMessage.value;

                if (isLoading && all.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (!isLoading && error.isNotEmpty && all.isEmpty) {
                  return _ErrorState(message: error, onRetry: _c.reload);
                }

                final filtered = _filtered(all);
                final active = filtered
                    .where((r) => r.status != ReportStatus.resolved)
                    .toList();
                final history = filtered
                    .where((r) => r.status == ReportStatus.resolved)
                    .toList();

                return RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  onRefresh: _c.reload,
                  child: ListView(
                    controller: _scrollCtrl,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    children: [
                      if (error.isNotEmpty) ...[
                        Text(
                          error,
                          style: const TextStyle(
                            color: AppColors.priorityCritical,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (_selectedFilter != 'Resolved') ...[
                        _SectionHeader(
                          title: 'Active Reports',
                          count: '${active.length} reports',
                        ),
                        const SizedBox(height: 12),
                        if (active.isEmpty)
                          const _EmptySectionCard(
                            message: 'No active reports for this filter.',
                          )
                        else
                          ...active.map(
                            (report) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: ReportCard(
                                report: report,
                                onTap: () => _openReportDetail(report),
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                      ],
                      if (_selectedFilter == 'All' ||
                          _selectedFilter == 'Resolved') ...[
                        _SectionHeader(
                          title: 'History Reports',
                          count: '${history.length} resolved',
                        ),
                        const SizedBox(height: 12),
                        if (history.isEmpty)
                          const _EmptySectionCard(
                            message: 'No resolved reports yet.',
                          )
                        else
                          ...history.map(
                            (report) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: ReportCard(
                                report: report,
                                onTap: () => _openReportDetail(report),
                              ),
                            ),
                          ),
                      ],
                      if (isLoadingMore)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),

      // 4. Bottom Navigation Bar
      bottomNavigationBar: widget.showBottomNav
          ? Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: BottomNavigationBar(
                currentIndex: _currentNavIndex,
                onTap: (index) {
                  setState(() => _currentNavIndex = index);
                  // TODO: Hubungkan ke tab Home / Discussion / More jika halaman lain sudah siap
                },
                type: BottomNavigationBarType.fixed,
                backgroundColor: AppColors.surface,
                selectedItemColor: AppColors.primary,
                unselectedItemColor: AppColors.textMuted,
                selectedFontSize: 12,
                unselectedFontSize: 12,
                elevation: 0,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined),
                    activeIcon: Icon(Icons.home_rounded),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.assignment_outlined),
                    activeIcon: Icon(Icons.assignment_rounded),
                    label: 'Reports',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.forum_outlined),
                    activeIcon: Icon(Icons.forum_rounded),
                    label: 'Discussion',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.more_horiz_rounded),
                    label: 'More',
                  ),
                ],
              ),
            )
          : null,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String count;

  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          count,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _EmptySectionCard extends StatelessWidget {
  final String message;

  const _EmptySectionCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 40,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
