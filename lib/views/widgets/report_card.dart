import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/report_model.dart';
import 'status_badge.dart';

class ReportCard extends StatelessWidget {
  final ReportModel report;
  final VoidCallback? onTap;

  const ReportCard({super.key, required this.report, this.onTap});

  String get _facilityTitle {
    final room = report.roomNumber;
    if (room != null && room.isNotEmpty) {
      return '${report.category} $room';
    }
    return report.category;
  }

  String get _locationText {
    final building = report.buildingName ?? 'Unknown Building';
    final room = report.roomNumber;
    return room != null && room.isNotEmpty ? '$building • $room' : building;
  }

  String get _shortDescription {
    if (report.description != null && report.description!.trim().isNotEmpty) {
      return report.description!.trim();
    }
    if (report.issueDetails.isNotEmpty) {
      return report.issueDetails.join(', ');
    }
    return 'No description provided';
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'ac':
        return Icons.ac_unit_rounded;
      case 'wi-fi':
      case 'wifi':
        return Icons.wifi_rounded;
      case 'plumbing':
        return Icons.water_drop_rounded;
      default:
        return Icons.build_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Baris atas: Ikon kategori, Judul fasilitas, dan Status badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _categoryIcon(report.category),
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _facilityTitle,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 13,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _locationText,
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
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge.status(report.status),
                ],
              ),
              const SizedBox(height: 12),

              // Deskripsi singkat
              Text(
                _shortDescription,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),

              // Baris bawah: Priority badge & panah detail
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (report.priority != null && report.priority!.isNotEmpty)
                    StatusBadge.priority(report.priority!)
                  else
                    const SizedBox.shrink(),
                  const Row(
                    children: [
                      Text(
                        'View detail',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
