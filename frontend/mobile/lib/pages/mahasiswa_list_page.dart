import 'package:flutter/material.dart';

import '../models/mahasiswa.dart';
import '../services/api_exception.dart';
import '../state/mahasiswa_store.dart';
import '../theme/app_theme.dart';
import '../utils/app_route.dart';
import '../utils/mahasiswa_filter.dart';
import '../widgets/app_header.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/mahasiswa_card.dart';
import '../widgets/search_field.dart';
import 'mahasiswa_detail_page.dart';
import 'mahasiswa_form_page.dart';

/// Halaman daftar mahasiswa dengan pencarian dan filter.
class MahasiswaListPage extends StatefulWidget {
  const MahasiswaListPage({super.key, required this.store});

  final MahasiswaStore store;

  @override
  State<MahasiswaListPage> createState() => _MahasiswaListPageState();
}

class _MahasiswaListPageState extends State<MahasiswaListPage> {
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  String? _selectedProdi;
  int? _selectedSemester;
  bool _isDeleting = false;

  MahasiswaStore get _store => widget.store;

  bool get _hasFilter =>
      _query.trim().isNotEmpty ||
      _selectedProdi != null ||
      _selectedSemester != null;

  List<Mahasiswa> get _filtered {
    return filterMahasiswa(
      _store.items,
      query: _query,
      programStudi: _selectedProdi,
      semester: _selectedSemester,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final error = await _store.load();
    if (!mounted) return;
    if (error != null && _store.hasData) {
      showErrorSnackBar(context, error);
    }
  }

  Future<void> _bukaForm([Mahasiswa? mahasiswa]) async {
    final message = await Navigator.of(context)
        .push<String>(appRoute(MahasiswaFormPage(mahasiswa: mahasiswa)));

    if (!mounted || message == null) return;
    final error = await _store.load(showLoading: false);
    if (!mounted) return;

    if (error == null) {
      showSuccessSnackBar(context, message);
    } else {
      showErrorSnackBar(context, error);
    }
  }

  Future<void> _bukaDetail(Mahasiswa mahasiswa) async {
    final message = await Navigator.of(context).push<String>(
      appRoute(MahasiswaDetailPage(mahasiswa: mahasiswa, store: _store)),
    );

    if (!mounted || message == null) return;
    final error = await _store.load(showLoading: false);
    if (!mounted) return;

    if (error == null) {
      showSuccessSnackBar(context, message);
    } else {
      showErrorSnackBar(context, error);
    }
  }

  Future<void> _hapusMahasiswa(Mahasiswa mahasiswa) async {
    final dikonfirmasi = await showDeleteConfirmation(context, mahasiswa);
    if (!dikonfirmasi || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await _store.delete(mahasiswa.id);
      if (!mounted) return;
      showSuccessSnackBar(context, 'Data ${mahasiswa.nama} berhasil dihapus');
    } on ApiException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, error.message);
    } catch (_) {
      if (!mounted) return;
      showErrorSnackBar(context, 'Gagal menghapus data. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  void _resetFilter() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedProdi = null;
      _selectedSemester = null;
    });
  }

  Future<void> _pilihProdi() async {
    final options = _store.programStudiOptions;
    final hasil = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return _FilterSheet(
          title: 'Filter Program Studi',
          subtitle: 'Pilih program studi yang ingin ditampilkan.',
          options: [
            ChoiceChip(
              label: const Text('Semua Program Studi'),
              selected: _selectedProdi == null,
              onSelected: (_) => Navigator.of(sheetContext).pop(''),
            ),
            ...options.map(
              (prodi) => ChoiceChip(
                label: Text(prodi),
                selected: _selectedProdi == prodi,
                onSelected: (_) => Navigator.of(sheetContext).pop(prodi),
              ),
            ),
          ],
        );
      },
    );

    if (hasil == null || !mounted) return;
    setState(() => _selectedProdi = hasil.isEmpty ? null : hasil);
  }

  Future<void> _pilihSemester() async {
    final options = _store.semesterOptions;
    final hasil = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return _FilterSheet(
          title: 'Filter Semester',
          subtitle: 'Pilih semester yang ingin ditampilkan.',
          options: [
            ChoiceChip(
              label: const Text('Semua Semester'),
              selected: _selectedSemester == null,
              onSelected: (_) => Navigator.of(sheetContext).pop(0),
            ),
            ...options.map(
              (semester) => ChoiceChip(
                label: Text('Semester $semester'),
                selected: _selectedSemester == semester,
                onSelected: (_) => Navigator.of(sheetContext).pop(semester),
              ),
            ),
          ],
        );
      },
    );

    if (hasil == null || !mounted) return;
    setState(() => _selectedSemester = hasil == 0 ? null : hasil);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final filtered = _filtered;
        final signature =
            '${_query}_${_selectedProdi}_${_selectedSemester}_${_store.items.length}_${_store.isLoading}_${_store.error}';

        return Column(
          children: [
            AppHeader(
              title: 'Data Mahasiswa',
              subtitle: _store.isLoading
                  ? 'Memuat data mahasiswa...'
                  : '${_store.items.length} mahasiswa terdaftar',
              icon: Icons.people_alt_rounded,
              trailing: HeaderIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Muat ulang data',
                isLoading: _store.isLoading,
                onPressed: _refresh,
              ),
              child: SearchField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                onClear: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterButton(
                      icon: Icons.school_outlined,
                      label: _selectedProdi ?? 'Semua Prodi',
                      active: _selectedProdi != null,
                      onTap: _pilihProdi,
                    ),
                    const SizedBox(width: 8),
                    _FilterButton(
                      icon: Icons.calendar_month_outlined,
                      label: _selectedSemester == null
                          ? 'Semua Semester'
                          : 'Semester $_selectedSemester',
                      active: _selectedSemester != null,
                      onTap: _pilihSemester,
                    ),
                    if (_hasFilter) ...[
                      const SizedBox(width: 4),
                      TextButton.icon(
                        onPressed: _resetFilter,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        icon: const Icon(Icons.restart_alt_rounded, size: 17),
                        label: const Text('Reset'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  Text(
                    _hasFilter
                        ? '${filtered.length} dari ${_store.items.length} mahasiswa'
                        : '${filtered.length} mahasiswa',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  if (_isDeleting)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      layoutBuilder: (currentChild, previousChildren) {
                        return Stack(
                          fit: StackFit.expand,
                          children: [...previousChildren, ?currentChild],
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(signature),
                        child: _buildContent(filtered),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 20,
                    bottom: 16,
                    child: FloatingActionButton.extended(
                      heroTag: 'fab-tambah-mahasiswa',
                      onPressed: _isDeleting ? null : () => _bukaForm(),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Tambah'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(List<Mahasiswa> filtered) {
    if (_store.isLoading && !_store.hasData) {
      return const _ListSkeleton();
    }

    if (_store.error != null && !_store.hasData) {
      return ErrorState(message: _store.error!, onRetry: () => _store.load());
    }

    if (!_store.hasData) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: _scrollableCenter(
          const EmptyState(
            icon: Icons.groups_2_outlined,
            title: 'Belum ada data mahasiswa',
            description:
                'Tekan tombol Tambah untuk memasukkan data mahasiswa pertama.',
          ),
        ),
      );
    }

    if (filtered.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: _scrollableCenter(
          EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Data tidak ditemukan',
            description: 'Coba ubah kata kunci atau reset filter program studi dan semester.',
            actionLabel: 'Reset Pencarian & Filter',
            actionIcon: Icons.restart_alt_rounded,
            onAction: _resetFilter,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 96),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final mahasiswa = filtered[index];
          return MahasiswaCard(
            mahasiswa: mahasiswa,
            onTap: () => _bukaDetail(mahasiswa),
            onEdit: () => _bukaForm(mahasiswa),
            onDelete: () => _hapusMahasiswa(mahasiswa),
          );
        },
      ),
    );
  }

  Widget _scrollableCenter(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? AppColors.primarySoft : AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 210),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active
                  ? AppColors.primary.withValues(alpha: 0.35)
                  : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    color: active ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 17,
                color: active ? AppColors.primary : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterSheet extends StatelessWidget {
  const _FilterSheet({
    required this.title,
    required this.subtitle,
    required this.options,
  });

  final String title;
  final String subtitle;
  final List<Widget> options;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 300),
              child: SingleChildScrollView(
                child: Wrap(spacing: 8, runSpacing: 8, children: options),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Tutup'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 96),
      itemCount: 3,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return Container(
          height: 154,
          decoration: BoxDecoration(
            color: AppColors.border.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
          ),
        );
      },
    );
  }
}
