import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/report_list_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../models/report_model.dart';
import '../routes/app_routes.dart';

class HomeView extends StatelessWidget {
  /// Dipanggil saat user menekan "See all" atau "4 active reports"
  final VoidCallback? onSeeAllReports;

  const HomeView({super.key, this.onSeeAllReports});

  ReportListController get _c => Get.find<ReportListController>();

  /// Laporan yang masih berjalan (belum Resolved).
  List<ReportModel> _activeOf(List<ReportModel> all) =>
      all.where((r) => r.status != ReportStatus.resolved).toList();

  Future<void> _openCreateForm() async {
    final created = await Get.toNamed(Routes.reportForm);
    if (created == true) await _c.reload();
  }

  Future<void> _openDetail(ReportModel report) async {
    await Get.toNamed(Routes.reportDetail, arguments: report.id);
    // Student bisa edit/hapus saat Pending, jadi muat ulang saat kembali.
    await _c.reload();
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Text(
          'Sign Out',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to log out from CampusCare?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Logout',
              style: TextStyle(
                color: AppColors.priorityCritical,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await Get.find<AuthController>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          final all = _c.reports.toList();
          final activeReports = _activeOf(all);
          final pendingCount = all
              .where((r) => r.status == ReportStatus.pending)
              .length;
          final inProgressCount = all
              .where((r) => r.status == ReportStatus.inProgress)
              .length;
          final isLoading = _c.isLoading.value;
          final error = _c.errorMessage.value;
          final firstLoad = isLoading && all.isEmpty;
          final failedEmpty = !isLoading && error.isNotEmpty && all.isEmpty;
          // Maks. 4 kartu di Home; selebihnya lewat "See all".
          final shown = activeReports.take(4).toList();

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: _c.reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              children: [
                // 1. Header Greeting
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hello,',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Get.find<AuthController>().user.value?.fullName ??
                              'Student',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      tooltip: 'Logout',
                      onPressed: () => _confirmLogout(context),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.border),
                        ),
                      ),
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 2. Primary CTA Button: + REPORT AN ISSUE
                SizedBox(
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _openCreateForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 22),
                    label: const Text(
                      'REPORT AN ISSUE',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 3. Kartu Statistik (Dipertahankan)
                Row(
                  children: [
                    Expanded(
                      child: _QuickStatCard(
                        label: 'Pending',
                        count: pendingCount,
                        color: AppColors.statusPending,
                        icon: Icons.schedule_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickStatCard(
                        label: 'In Progress',
                        count: inProgressCount,
                        color: AppColors.statusInProgress,
                        icon: Icons.engineering_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 4. Header: My Active Reports (tanpa Back / Next)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'My Active Reports',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (onSeeAllReports != null)
                      GestureDetector(
                        onTap: onSeeAllReports,
                        child: const Text(
                          'See all',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),

                // 5. Grid 2 Kolom Kartu Active Reports
                if (firstLoad)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else if (failedEmpty)
                  _HomeMessage(
                    icon: Icons.cloud_off_rounded,
                    message: error,
                    actionLabel: 'Try again',
                    onAction: _c.reload,
                  )
                else if (shown.isEmpty)
                  const _HomeMessage(
                    icon: Icons.check_circle_outline_rounded,
                    message:
                        'No active reports. Tap "Report an issue" to add one.',
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: shown.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 158,
                        ),
                    itemBuilder: (context, index) {
                      final report = shown[index];
                      return _ActiveReportCompactCard(
                        report: report,
                        onTap: () => _openDetail(report),
                      );
                    },
                  ),
                if (!firstLoad && !failedEmpty && error.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    error,
                    style: const TextStyle(
                      color: AppColors.priorityCritical,
                      fontSize: 12.5,
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                // 6. Baris Ringkasan: "4 active reports" & "Updates from your campus team"
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: onSeeAllReports,
                        child: Text(
                          '${activeReports.length} active reports',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          '•',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Updates from your campus team',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _HomeMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _HomeMessage({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: AppColors.textMuted),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _QuickStatCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActiveReportCompactCard extends StatelessWidget {
  final ReportModel report;
  final VoidCallback onTap;

  const _ActiveReportCompactCard({required this.report, required this.onTap});

  String get _cardTitle {
    final room = (report.roomNumber ?? '').trim();
    if (room.isEmpty) return report.category;
    return '${report.category} $room';
  }

  String get _issueSubtitle {
    if (report.issueDetails.isNotEmpty) {
      return report.issueDetails.first;
    }
    return report.description ?? '';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending':
        return AppColors.statusPending;
      case 'Verified':
        return AppColors.statusVerified;
      case 'In Progress':
        return AppColors.statusInProgress;
      case 'Resolved':
        return AppColors.statusResolved;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(report.status);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Judul: AC Room 201 / Wi-Fi Library / Plumbing
            Text(
              _cardTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),

            // Lokasi: Building A Floor 2 / Main library
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 13,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    report.buildingName ?? '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Masalah singkat: Not cooling / Water leaking / No connection / Leaking tap
            Text(
              _issueSubtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12.5,
              ),
            ),
            const Spacer(),

            // Status Badge di bagian bawah kartu
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: statusColor.withValues(alpha: 0.4)),
              ),
              child: Text(
                report.status,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
