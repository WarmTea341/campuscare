import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/report_detail_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../models/report_model.dart';

class AdminReportManagementView extends StatefulWidget {
  final VoidCallback onViewDetail;

  const AdminReportManagementView({super.key, required this.onViewDetail});

  @override
  State<AdminReportManagementView> createState() =>
      _AdminReportManagementViewState();
}

class _AdminReportManagementViewState extends State<AdminReportManagementView> {
  ReportDetailController get _c => Get.find<ReportDetailController>();

  final TextEditingController _notesCtrl = TextEditingController();
  Worker? _reportWorker;

  String? _selectedPriority;

  static const _priorities = ['Low', 'Medium', 'High', 'Critical'];
  static const _statuses = ['Pending', 'Verified', 'In Progress', 'Resolved'];

  @override
  void initState() {
    super.initState();
    _syncFromReport(_c.report.value);
    _reportWorker = ever<ReportModel?>(_c.report, _syncFromReport);
  }

  void _syncFromReport(ReportModel? report) {
    if (report == null || !mounted) return;
    setState(() {
      _selectedPriority = report.priority;
    });
    final nextNotes = report.adminNotes ?? '';
    if (_notesCtrl.text != nextNotes) {
      _notesCtrl.text = nextNotes;
    }
  }

  @override
  void dispose() {
    _reportWorker?.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String _formatReportId(String id) {
    final clean = id.trim();
    if (clean.length > 12) {
      return '#${clean.substring(0, 8).toUpperCase()}';
    }
    return clean.startsWith('#') ? clean : '#$clean';
  }

  String _reportTitle(ReportModel report) {
    final room = (report.roomNumber ?? '').trim();
    if (room.isEmpty) return report.category;
    return '${report.category} $room';
  }

  String _subtitle(ReportModel report) {
    if ((report.description ?? '').trim().isNotEmpty) {
      return report.description!.trim();
    }
    if (report.issueDetails.isNotEmpty) {
      return report.issueDetails.join(', ');
    }
    return 'No description provided';
  }

  String _locationText(ReportModel report) {
    final b = (report.buildingName ?? '').trim();
    final r = (report.roomNumber ?? '').trim();
    if (b.isNotEmpty && r.isNotEmpty) return '$b • $r';
    if (b.isNotEmpty) return b;
    if (r.isNotEmpty) return r;
    return 'Unknown location';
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

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'critical':
        return AppColors.priorityCritical;
      case 'high':
        return const Color(0xFFF97316);
      case 'medium':
        return const Color(0xFFEAB308);
      case 'low':
        return AppColors.primary;
      default:
        return AppColors.textSecondary;
    }
  }

  Future<void> _handleSave() async {
    final targetStatus = _c.nextStatus;
    if (targetStatus == null) return;

    final notes = _notesCtrl.text.trim();
    final saved = await _c.triage(
      priority: _selectedPriority,
      notes: notes.isEmpty ? null : notes,
    );

    if (saved && mounted) {
      Get.snackbar(
        'Report Updated',
        'Status moved to $targetStatus successfully.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary,
        borderColor: AppColors.primary,
        borderWidth: 1,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          final loading = _c.isLoading.value;
          final isBusy = _c.isBusy.value;
          final report = _c.report.value;
          final err = _c.errorMessage.value;
          final nextStatus = _c.nextStatus;

          return Column(
            children: [
              // 1. Header: Back + Report management + Triage #ID
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 20, 10),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        if (Navigator.of(context).canPop()) {
                          Get.back(result: true);
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: AppColors.textPrimary,
                              size: 14,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Back',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Report management',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (report != null)
                            Text(
                              'Triage ${_formatReportId(report.id)}',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Body
              Expanded(
                child: loading && report == null
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : report == null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: AppColors.textMuted,
                                size: 44,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                err.isNotEmpty ? err : 'Could not load report.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _c.load,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.background,
                                ),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        color: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        onRefresh: _c.load,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                          children: [
                            // Error banner
                            if (err.isNotEmpty)
                              Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.priorityCritical.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.priorityCritical
                                        .withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      color: AppColors.priorityCritical,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        err,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // CARD 1: Ringkasan Laporan + "View report detail"
                            _buildSummaryCard(report),
                            const SizedBox(height: 18),

                            // CARD 2: Priority Selector
                            _buildPriorityCard(report, nextStatus),
                            const SizedBox(height: 18),

                            // CARD 3: Status Selector (Sequential)
                            _buildStatusCard(report, nextStatus),
                            const SizedBox(height: 18),

                            // CARD 4: Admin Notes
                            _buildNotesCard(canEdit: nextStatus != null),
                            const SizedBox(height: 22),

                            // CTA Button: SAVE & UPDATE REPORT
                            SizedBox(
                              height: 54,
                              child: ElevatedButton(
                                onPressed: (nextStatus == null || isBusy)
                                    ? null
                                    : _handleSave,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.background,
                                  disabledBackgroundColor: AppColors.surface,
                                  disabledForegroundColor: AppColors.textMuted,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: isBusy
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: AppColors.background,
                                        ),
                                      )
                                    : Text(
                                        nextStatus == null
                                            ? 'REPORT RESOLVED'
                                            : 'SAVE & UPDATE REPORT',
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildSummaryCard(ReportModel report) {
    final statusColor = _statusColor(report.status);
    final displayPriority = _selectedPriority ?? report.priority;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul + Status & Priority badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  _reportTitle(report),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Wrap(
                spacing: 6,
                children: [
                  _Badge(label: report.status, color: statusColor),
                  if (displayPriority != null && displayPriority.isNotEmpty)
                    _Badge(
                      label: displayPriority,
                      color: _priorityColor(displayPriority),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Deskripsi singkat
          Text(
            _subtitle(report),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),

          // Lokasi
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 15,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _locationText(report),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 10),

          // Link "View report detail"
          InkWell(
            onTap: widget.onViewDetail,
            borderRadius: BorderRadius.circular(10),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'View report detail',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityCard(ReportModel report, String? nextStatus) {
    final isRequired = nextStatus == ReportStatus.verified;
    final canEdit = nextStatus != null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    'Priority',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (isRequired) ...[
                    const SizedBox(width: 6),
                    const Text(
                      '*',
                      style: TextStyle(
                        color: AppColors.priorityCritical,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ],
              ),
              if (_selectedPriority != null)
                Text(
                  _selectedPriority!,
                  style: TextStyle(
                    color: _priorityColor(_selectedPriority!),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Low / Medium / High / Critical',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            children: _priorities.map((p) {
              final selected = _selectedPriority == p;
              final color = _priorityColor(p);
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: p == _priorities.last ? 0 : 8,
                  ),
                  child: InkWell(
                    onTap: canEdit
                        ? () => setState(() => _selectedPriority = p)
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? color.withValues(alpha: 0.18)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? color : AppColors.border,
                          width: selected ? 1.4 : 1,
                        ),
                      ),
                      child: Text(
                        p,
                        style: TextStyle(
                          color: selected ? color : AppColors.textSecondary,
                          fontSize: 12.5,
                          fontWeight: selected
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(ReportModel report, String? nextStatus) {
    final currentIndex = _statuses.indexOf(report.status);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Status',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _formatReportId(report.id),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            nextStatus != null
                ? 'Saving will advance status from ${report.status} to $nextStatus.'
                : 'This report has reached its final Resolved status.',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.9,
            children: _statuses.asMap().entries.map((entry) {
              final idx = entry.key;
              final status = entry.value;
              final isCurrent = status == report.status;
              final isNext = status == nextStatus;
              final isPast = currentIndex >= 0 && idx < currentIndex;
              final color = _statusColor(status);

              Color borderColor = AppColors.border;
              Color bgColor = AppColors.background;
              Color textColor = AppColors.textMuted;

              if (isNext) {
                borderColor = AppColors.primary;
                bgColor = AppColors.primary.withValues(alpha: 0.16);
                textColor = AppColors.primary;
              } else if (isCurrent) {
                borderColor = color.withValues(alpha: 0.6);
                bgColor = color.withValues(alpha: 0.12);
                textColor = color;
              } else if (isPast) {
                borderColor = AppColors.border;
                bgColor = AppColors.background;
                textColor = AppColors.textSecondary;
              }

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: borderColor,
                    width: isNext ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isPast
                          ? Icons.check_circle_rounded
                          : isNext
                          ? Icons.arrow_circle_right_rounded
                          : isCurrent
                          ? Icons.radio_button_checked_rounded
                          : Icons.lock_outline_rounded,
                      size: 16,
                      color: textColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        status,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 13,
                          fontWeight: (isNext || isCurrent)
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard({required bool canEdit}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Admin notes',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notesCtrl,
            enabled: canEdit,
            maxLines: 4,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              height: 1.45,
            ),
            decoration: InputDecoration(
              hintText: 'Add inspection notes or an update for the student...',
              hintStyle: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13.5,
              ),
              filled: true,
              fillColor: AppColors.background,
              contentPadding: const EdgeInsets.all(14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.4,
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
