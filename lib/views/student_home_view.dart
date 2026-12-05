import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/report_list_controller.dart';
import '../core/constants/app_constants.dart';
import '../models/report_model.dart';
import '../routes/app_routes.dart';

/// Student dashboard. Reads state only from ReportListController and AuthController.
class StudentHomeView extends StatefulWidget {
  const StudentHomeView({super.key});

  @override
  State<StudentHomeView> createState() => _StudentHomeViewState();
}

class _StudentHomeViewState extends State<StudentHomeView> {
  static const _bgColor = Color(0xFF0D1612);
  static const _panelColor = Color(0xFF14201A);
  static const _panelBorder = Color(0xFF1F2F27);
  static const _cardColor = Color(0xFF17241E);
  static const _cardBorder = Color(0xFF24352C);
  static const _iconBoxColor = Color(0xFF2B3B33);
  static const _accentGreen = Color(0xFF278B5B);
  static const _mintText = Color(0xFF7EC89E);
  static const _mutedText = Color(0xFF9AA6A0);
  static const _subText = Color(0xFFC5D0CA);

  final _scrollCtrl = ScrollController();

  ReportListController get _list => Get.find<ReportListController>();
  AuthController get _auth => Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 160 &&
        _list.hasMore.value &&
        !_list.isLoadingMore.value) {
      _list.loadMore();
    }
  }

  Future<void> _openCreateForm() async {
    final result = await Get.toNamed(Routes.reportForm);
    if (result == true) {
      await _list.reload();
    }
  }

  Future<void> _openReportDetail(ReportModel report) async {
    final result = await Get.toNamed(Routes.reportDetail, arguments: report.id);
    if (result == true) {
      await _list.reload();
    }
  }

  Future<void> _handleSignOut() async {
    await _auth.signOut();
    if (!mounted) return;
    final err = _auth.errorMessage.value;
    if (err.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: RefreshIndicator(
          color: _mintText,
          backgroundColor: _panelColor,
          onRefresh: _list.reload,
          child: CustomScrollView(
            controller: _scrollCtrl,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Top Greeting, Explicit Sign Out, & Primary CTA Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _panelColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _panelBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hello,',
                                    style: TextStyle(
                                      color: _subText,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Student',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Obx(() {
                              final signingOut = _auth.isLoading.value;
                              return OutlinedButton.icon(
                                onPressed: signingOut ? null : _handleSignOut,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: _subText,
                                  side: const BorderSide(color: _cardBorder),
                                  minimumSize: const Size(48, 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.logout_rounded,
                                  size: 18,
                                ),
                                label: const Text(
                                  'Sign Out',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: _openCreateForm,
                          style: FilledButton.styleFrom(
                            backgroundColor: _accentGreen,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(52),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 20),
                          label: const Text(
                            'REPORT AN ISSUE',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Main Reports Container
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                    decoration: BoxDecoration(
                      color: _panelColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _panelBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header Row with >= 48dp Touch Targets
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'My Active Reports',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Obx(() {
                              final canMore =
                                  _list.hasMore.value &&
                                  !_list.isLoadingMore.value;
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextButton(
                                    onPressed: _list.reload,
                                    style: TextButton.styleFrom(
                                      foregroundColor: _mintText,
                                      minimumSize: const Size(48, 48),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                    ),
                                    child: const Text(
                                      'Refresh',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (canMore) ...[
                                    const SizedBox(width: 4),
                                    TextButton(
                                      onPressed: _list.loadMore,
                                      style: TextButton.styleFrom(
                                        foregroundColor: _mintText,
                                        minimumSize: const Size(48, 48),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                      ),
                                      child: const Text(
                                        'Next',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            }),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Status Filter Chips (48dp touch height + 8dp spacing)
                        Obx(() {
                          final activeFilter = _list.statusFilter.value;
                          final filters = <String?>[null, ...ReportStatus.all];
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: filters.map((status) {
                                final selected = activeFilter == status;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(status ?? 'All'),
                                    selected: selected,
                                    onSelected: (_) => _list.setFilter(status),
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.padded,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    backgroundColor: _cardColor,
                                    selectedColor: const Color(0xFF243B30),
                                    side: BorderSide(
                                      color: selected ? _mintText : _cardBorder,
                                    ),
                                    labelStyle: TextStyle(
                                      color: selected ? _mintText : _mutedText,
                                      fontSize: 13,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        }),
                        const SizedBox(height: 14),

                        // Error Banner (keeps existing rows visible)
                        Obx(() {
                          final err = _list.errorMessage.value;
                          if (err.isEmpty) return const SizedBox.shrink();
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3A1D1D),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFF6B2D2D),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: Color(0xFFFF8A8A),
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    err,
                                    style: const TextStyle(
                                      color: Color(0xFFFFB4B4),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                        // Grid / Loading / Empty State
                        Obx(() {
                          final loading = _list.isLoading.value;
                          final items = _list.reports.toList();

                          if (loading && items.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 48),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: _mintText,
                                ),
                              ),
                            );
                          }

                          if (!loading && items.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.inbox_outlined,
                                    color: _mutedText,
                                    size: 40,
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'No reports found',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Tap "+ REPORT AN ISSUE" above to submit your first report.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _mutedText,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: items.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      childAspectRatio: 0.76,
                                    ),
                                itemBuilder: (context, index) {
                                  final report = items[index];
                                  return _StudentReportCard(
                                    report: report,
                                    onTap: () => _openReportDetail(report),
                                  );
                                },
                              ),
                              if (_list.isLoadingMore.value)
                                const Padding(
                                  padding: EdgeInsets.only(top: 16),
                                  child: Center(
                                    child: SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: _mintText,
                                      ),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 16),
                              Text(
                                '${items.length} active ${items.length == 1 ? 'report' : 'reports'} · Updates from your campus team',
                                style: const TextStyle(
                                  color: _mutedText,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentReportCard extends StatelessWidget {
  const _StudentReportCard({required this.report, required this.onTap});

  final ReportModel report;
  final VoidCallback onTap;

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'ac':
        return Icons.air_rounded;
      case 'wi-fi':
      case 'wifi':
      case 'network':
      case 'internet':
        return Icons.wifi_rounded;
      case 'plumbing':
      case 'water':
        return Icons.plumbing_rounded;
      case 'electrical':
      case 'electricity':
        return Icons.bolt_rounded;
      case 'furniture':
        return Icons.chair_outlined;
      case 'cleanliness':
        return Icons.cleaning_services_outlined;
      default:
        return Icons.build_outlined;
    }
  }

  ({Color bg, Color fg}) _statusColors(String status) {
    switch (status) {
      case ReportStatus.verified:
        return (bg: const Color(0xFF22382B), fg: const Color(0xFF74C697));
      case ReportStatus.inProgress:
        return (bg: const Color(0xFF212E3C), fg: const Color(0xFF8FB2D9));
      case ReportStatus.resolved:
        return (bg: const Color(0xFF1B3A32), fg: const Color(0xFF5CD6B3));
      case ReportStatus.pending:
      default:
        return (bg: const Color(0xFF36291A), fg: const Color(0xFFD99B52));
    }
  }

  @override
  Widget build(BuildContext context) {
    final room = report.roomNumber;
    final title = (room != null && room.isNotEmpty)
        ? '${report.category} $room'
        : report.category;
    final subtitle =
        (report.buildingName != null && report.buildingName!.isNotEmpty)
        ? report.buildingName!
        : 'Campus Facility';
    final detail = report.issueDetails.isNotEmpty
        ? report.issueDetails.join(', ')
        : ((report.description != null && report.description!.isNotEmpty)
              ? report.description!
              : 'Issue reported');
    final badge = _statusColors(report.status);

    return Material(
      color: _StudentHomeViewState._cardColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _StudentHomeViewState._cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 76,
                decoration: BoxDecoration(
                  color: _StudentHomeViewState._iconBoxColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(
                  _categoryIcon(report.category),
                  size: 34,
                  color: const Color(0xFF8EC5A5),
                ),
              ),
              const SizedBox(height: 12),

              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),

              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _StudentHomeViewState._mutedText,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 6),

              Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _StudentHomeViewState._subText,
                  fontSize: 12,
                ),
              ),
              const Spacer(),

              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 10,
                ),
                decoration: BoxDecoration(
                  color: badge.bg,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  report.status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: badge.fg,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
