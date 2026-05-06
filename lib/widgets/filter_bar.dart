// lib/widgets/filter_bar.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../theme.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        return SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _FilterChip(
                label: 'All',
                icon: Icons.list_alt,
                filter: FilterType.all,
                count: provider.totalCount,
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Pending',
                icon: Icons.hourglass_empty,
                filter: FilterType.pending,
                count: provider.pendingCount,
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Completed',
                icon: Icons.check_circle_outline,
                filter: FilterType.completed,
                count: provider.completedCount,
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Overdue',
                icon: Icons.warning_amber_rounded,
                filter: FilterType.overdue,
                count: provider.overdueCount,
                danger: true,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final FilterType filter;
  final int count;
  final bool danger;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.filter,
    required this.count,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final isActive = provider.currentFilter == filter;
    final color = danger ? AppTheme.danger : AppTheme.accent;

    return GestureDetector(
      onTap: () => provider.setFilter(filter),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color : AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? color : AppTheme.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isActive ? Colors.white : AppTheme.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                color: isActive ? Colors.white : AppTheme.textSecondary,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isActive
                    ? Colors.white.withValues(alpha: 0.25)
                    : AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isActive ? Colors.white : AppTheme.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
