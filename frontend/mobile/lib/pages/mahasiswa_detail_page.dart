import 'package:flutter/material.dart';

import '../models/mahasiswa.dart';
import '../services/api_exception.dart';
import '../services/mahasiswa_service.dart';
import '../state/mahasiswa_store.dart';
import '../theme/app_theme.dart';
import '../utils/app_route.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/confirm_delete_dialog.dart';
import 'mahasiswa_form_page.dart';

/// Halaman detail satu mahasiswa.
class MahasiswaDetailPage extends StatefulWidget {
  const MahasiswaDetailPage({
    super.key,
    required this.mahasiswa,
    required this.store,
  });

  final Mahasiswa mahasiswa;
  final MahasiswaStore store;

  @override
  State<MahasiswaDetailPage> createState() => _MahasiswaDetailPageState();
}

class _MahasiswaDetailPageState extends State<MahasiswaDetailPage> {
  final MahasiswaService _service = MahasiswaService();

  late Mahasiswa _mahasiswa;
  bool _isRefreshing = true;
  bool _isDeleting = false;
  String? _refreshError;

  @override
  void initState() {
    super.initState();
    _mahasiswa = widget.mahasiswa;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      final data = await _service.getById(_mahasiswa.id);
      if (!mounted) return;
      setState(() {
        _mahasiswa = data;
        _isRefreshing = false;
        _refreshError = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isRefreshing = false;
        _refreshError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isRefreshing = false;
        _refreshError = 'Gagal memperbarui detail mahasiswa.';
      });
    }
  }

  Future<void> _edit() async {
    final message = await Navigator.of(context)
        .push<String>(appRoute(MahasiswaFormPage(mahasiswa: _mahasiswa)));

    if (!mounted || message == null) return;

    setState(() => _isRefreshing = true);
    final error = await widget.store.load(showLoading: false);
    await _loadDetail();
    if (!mounted) return;

    if (error == null) {
      showSuccessSnackBar(context, message);
    } else {
      showErrorSnackBar(context, error);
    }
  }

  Future<void> _hapus() async {
    final dikonfirmasi = await showDeleteConfirmation(context, _mahasiswa);
    if (!dikonfirmasi || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await widget.store.delete(_mahasiswa.id);
      if (!mounted) return;
      Navigator.of(context).pop('Data ${_mahasiswa.nama} berhasil dihapus');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Mahasiswa'),
        leading: IconButton(
          onPressed: _isDeleting ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Kembali',
        ),
        actions: [
          IconButton(
            onPressed: _isDeleting ? null : _edit,
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit data',
          ),
          const SizedBox(width: 6),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                if (_isRefreshing)
                  const LinearProgressIndicator(minHeight: 2.5),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                    children: [
                      _buildProfileCard(),
                      if (_refreshError != null) ...[
                        const SizedBox(height: 12),
                        _buildErrorBanner(),
                      ],
                      const SizedBox(height: 16),
                      _buildInfoCard(),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _isDeleting ? null : _edit,
                        icon: const Icon(Icons.edit_rounded, size: 20),
                        label: const Text('Edit Data Mahasiswa'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _isDeleting ? null : _hapus,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          side: BorderSide(
                            color: AppColors.danger.withValues(alpha: 0.35),
                          ),
                        ),
                        icon: _isDeleting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                              ),
                        label: Text(
                          _isDeleting ? 'Menghapus...' : 'Hapus Data',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Data tersimpan di database MySQL',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    final perempuan = _mahasiswa.jenisKelamin == 'Perempuan';

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primaryDark,
            AppColors.primary,
            AppColors.primaryLight,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Hero(
            tag: 'avatar-${_mahasiswa.id}',
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.35),
                  width: 2,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                _mahasiswa.inisial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _mahasiswa.nama,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.badge_outlined, size: 14, color: Colors.white),
                const SizedBox(width: 5),
                Text(
                  _mahasiswa.npm,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _ProfileChip(
                icon: perempuan ? Icons.female_rounded : Icons.male_rounded,
                label: _mahasiswa.jenisKelamin,
              ),
              _ProfileChip(
                icon: Icons.calendar_month_outlined,
                label: 'Semester ${_mahasiswa.semester}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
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
          const Row(
            children: [
              Icon(
                Icons.person_search_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              SizedBox(width: 8),
              Text(
                'Informasi Lengkap',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _DetailRow(
            icon: Icons.badge_outlined,
            label: 'NPM',
            value: _mahasiswa.npm,
          ),
          const Divider(height: 22),
          _DetailRow(
            icon: Icons.person_outline_rounded,
            label: 'Nama Lengkap',
            value: _mahasiswa.nama,
          ),
          const Divider(height: 22),
          _DetailRow(
            icon: _mahasiswa.jenisKelamin == 'Perempuan'
                ? Icons.female_rounded
                : Icons.male_rounded,
            label: 'Jenis Kelamin',
            value: _mahasiswa.jenisKelamin,
          ),
          const Divider(height: 22),
          _DetailRow(
            icon: Icons.school_outlined,
            label: 'Program Studi',
            value: _mahasiswa.programStudi,
          ),
          const Divider(height: 22),
          _DetailRow(
            icon: Icons.calendar_month_outlined,
            label: 'Semester',
            value: 'Semester ${_mahasiswa.semester}',
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.warning,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _refreshError!,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() => _isRefreshing = true);
              _loadDetail();
            },
            child: const Text('Coba'),
          ),
        ],
      ),
    );
  }
}

class _ProfileChip extends StatelessWidget {
  const _ProfileChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
