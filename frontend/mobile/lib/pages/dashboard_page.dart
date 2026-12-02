import 'package:flutter/material.dart';

import '../state/mahasiswa_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/error_state.dart';

/// Dashboard ringkasan data mahasiswa.
class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.store,
    required this.onSeeData,
  });

  final MahasiswaStore store;
  final VoidCallback onSeeData;

  Future<void> _refresh(BuildContext context) async {
    final error = await store.load();
    if (error != null && context.mounted && store.hasData) {
      showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.items;
        final total = items.length;
        final lakiLaki = items
            .where((item) => item.jenisKelamin == 'Laki-laki')
            .length;
        final perempuan = items
            .where((item) => item.jenisKelamin == 'Perempuan')
            .length;

        final prodiCounts = <String, int>{};
        for (final item in items) {
          prodiCounts.update(
            item.programStudi,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
        }
        final prodiEntries = prodiCounts.entries.toList()
          ..sort((a, b) {
            final byCount = b.value.compareTo(a.value);
            return byCount != 0 ? byCount : a.key.compareTo(b.key);
          });

        return Column(
          children: [
            AppHeader(
              title: 'Dashboard',
              subtitle: 'Ringkasan data mahasiswa',
              icon: Icons.space_dashboard_rounded,
              trailing: HeaderIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Muat ulang data',
                isLoading: store.isLoading,
                onPressed: () => _refresh(context),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _refresh(context),
                child: _buildBody(
                  context,
                  total: total,
                  lakiLaki: lakiLaki,
                  perempuan: perempuan,
                  prodiEntries: prodiEntries,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required int total,
    required int lakiLaki,
    required int perempuan,
    required List<MapEntry<String, int>> prodiEntries,
  }) {
    if (store.isLoading && !store.hasData) {
      return const _DashboardSkeleton();
    }

    if (store.error != null && !store.hasData) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.45,
            child: ErrorState(
              message: store.error!,
              onRetry: () => store.load(),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        _TotalCard(total: total),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _GenderStatCard(
                label: 'Laki-laki',
                count: lakiLaki,
                total: total,
                icon: Icons.male_rounded,
                color: AppColors.primary,
                countKey: const Key('dashboard-male'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _GenderStatCard(
                label: 'Perempuan',
                count: perempuan,
                total: total,
                icon: Icons.female_rounded,
                color: AppColors.accent,
                countKey: const Key('dashboard-female'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ProgramStudiCard(
          entries: prodiEntries,
          total: total,
          onSeeData: onSeeData,
        ),
        const SizedBox(height: 16),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sync_rounded, size: 14, color: AppColors.textSecondary),
            SizedBox(width: 6),
            Flexible(
              child: Text(
                'Statistik dihitung otomatis dari data REST API',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Mahasiswa',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _AnimatedCount(
                      key: const Key('dashboard-total'),
                      value: total,
                      style: const TextStyle(
                        fontSize: 34,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 3),
                      child: Text(
                        'mahasiswa',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Flexible(
                      child: Text(
                        'Tersimpan di database MySQL',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.groups_2_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }
}

class _GenderStatCard extends StatelessWidget {
  const _GenderStatCard({
    required this.label,
    required this.count,
    required this.total,
    required this.icon,
    required this.color,
    required this.countKey,
  });

  final String label;
  final int count;
  final int total;
  final IconData icon;
  final Color color;
  final Key countKey;

  @override
  Widget build(BuildContext context) {
    final persen = total == 0 ? 0 : (count / total * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$persen%',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _AnimatedCount(
            key: countKey,
            value: count,
            style: const TextStyle(
              fontSize: 24,
              height: 1,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgramStudiCard extends StatelessWidget {
  const _ProgramStudiCard({
    required this.entries,
    required this.total,
    required this.onSeeData,
  });

  final List<MapEntry<String, int>> entries;
  final int total;
  final VoidCallback onSeeData;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: AppColors.primary,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Program Studi',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Sebaran mahasiswa per program studi',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${entries.length} prodi',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'Belum ada data program studi.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            ...entries.map((entry) {
              final rasio = total == 0 ? 0.0 : entry.value / total;
              return Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${entry.value} mahasiswa',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: rasio),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return LinearProgressIndicator(
                            value: value,
                            minHeight: 6,
                            backgroundColor: AppColors.primarySoft,
                            valueColor: const AlwaysStoppedAnimation(
                              AppColors.primary,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 2),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: onSeeData,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.surfaceMuted,
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.people_alt_outlined, size: 18),
              label: const Text('Lihat Data Mahasiswa'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedCount extends StatelessWidget {
  const _AnimatedCount({super.key, required this.value, required this.style});

  final int value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) {
        return Text('${animated.round()}', style: style);
      },
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: const [
        _SkeletonBox(height: 126, radius: 20),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _SkeletonBox(height: 120, radius: 18)),
            SizedBox(width: 12),
            Expanded(child: _SkeletonBox(height: 120, radius: 18)),
          ],
        ),
        SizedBox(height: 12),
        _SkeletonBox(height: 220, radius: 20),
      ],
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.height, required this.radius});

  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.border.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
