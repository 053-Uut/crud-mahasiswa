import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/program_studi.dart';
import '../models/mahasiswa.dart';
import '../services/api_exception.dart';
import '../services/mahasiswa_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_snackbar.dart';

/// Halaman form untuk menambah atau mengedit data mahasiswa.
class MahasiswaFormPage extends StatefulWidget {
  const MahasiswaFormPage({super.key, this.mahasiswa});

  /// Jika null berarti mode tambah, jika terisi berarti mode edit.
  final Mahasiswa? mahasiswa;

  @override
  State<MahasiswaFormPage> createState() => _MahasiswaFormPageState();
}

class _MahasiswaFormPageState extends State<MahasiswaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = MahasiswaService();

  late final TextEditingController _npmController;
  late final TextEditingController _namaController;

  String? _jenisKelamin;
  String? _programStudi;
  int? _semester;
  bool _isSaving = false;

  bool get _isEdit => widget.mahasiswa != null;

  @override
  void initState() {
    super.initState();
    final data = widget.mahasiswa;
    _npmController = TextEditingController(text: data?.npm ?? '');
    _namaController = TextEditingController(text: data?.nama ?? '');
    _jenisKelamin = data?.jenisKelamin;
    _programStudi = data != null && opsiProgramStudi.contains(data.programStudi)
        ? data.programStudi
        : null;
    _semester = data?.semester;
  }

  @override
  void dispose() {
    _npmController.dispose();
    _namaController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_jenisKelamin == null || _programStudi == null || _semester == null) {
      return;
    }

    setState(() => _isSaving = true);

    final data = Mahasiswa(
      id: widget.mahasiswa?.id ?? 0,
      npm: _npmController.text.trim(),
      nama: _namaController.text.trim(),
      jenisKelamin: _jenisKelamin!,
      programStudi: _programStudi!,
      semester: _semester!,
    );

    try {
      if (_isEdit) {
        await _service.update(data);
      } else {
        await _service.create(data);
      }

      if (!mounted) return;
      Navigator.of(context).pop(
        _isEdit
            ? 'Data mahasiswa berhasil diperbarui'
            : 'Mahasiswa berhasil ditambahkan',
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);

      final detail = error.fieldErrors.values.isNotEmpty
          ? error.fieldErrors.values.first
          : null;
      showErrorSnackBar(
        context,
        detail == null ? error.message : '${error.message}: $detail',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      showErrorSnackBar(context, 'Terjadi kesalahan. Silakan coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Mahasiswa' : 'Tambah Mahasiswa'),
        leading: IconButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Kembali',
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoBanner(),
                      const SizedBox(height: 24),
                      _SectionTitle(
                        icon: Icons.person_outline_rounded,
                        title: 'Data Pribadi',
                        subtitle: 'NPM, nama lengkap, dan jenis kelamin.',
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _npmController,
                        enabled: !_isSaving,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        maxLength: 20,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'NPM',
                          hintText: 'Contoh: 2210012345',
                          prefixIcon: Icon(Icons.badge_outlined),
                          counterText: '',
                        ),
                        validator: (value) {
                          final npm = value?.trim() ?? '';
                          if (npm.isEmpty) return 'NPM wajib diisi';
                          if (!RegExp(r'^\d{5,20}$').hasMatch(npm)) {
                            return 'NPM harus berupa 5 sampai 20 digit angka';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _namaController,
                        enabled: !_isSaving,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap',
                          hintText: 'Contoh: Ahmad Fauzi',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: (value) {
                          final nama = value?.trim() ?? '';
                          if (nama.isEmpty) return 'Nama wajib diisi';
                          if (nama.length < 3) return 'Nama minimal 3 karakter';
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      _buildJenisKelamin(),
                      const SizedBox(height: 26),
                      _SectionTitle(
                        icon: Icons.school_outlined,
                        title: 'Data Akademik',
                        subtitle: 'Program studi dan semester saat ini.',
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _programStudi,
                        decoration: const InputDecoration(
                          labelText: 'Program Studi',
                          prefixIcon: Icon(Icons.school_outlined),
                        ),
                        hint: const Text('Pilih program studi'),
                        items: opsiProgramStudi
                            .map(
                              (prodi) => DropdownMenuItem<String>(
                                value: prodi,
                                child: Text(prodi),
                              ),
                            )
                            .toList(),
                        onChanged: _isSaving
                            ? null
                            : (value) => setState(() => _programStudi = value),
                        validator: (value) => value == null
                            ? 'Program studi wajib dipilih'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        initialValue: _semester,
                        decoration: const InputDecoration(
                          labelText: 'Semester',
                          prefixIcon: Icon(Icons.calendar_month_outlined),
                        ),
                        hint: const Text('Pilih semester'),
                        items: List.generate(14, (index) {
                          final semester = index + 1;
                          return DropdownMenuItem<int>(
                            value: semester,
                            child: Text('Semester $semester'),
                          );
                        }),
                        onChanged: _isSaving
                            ? null
                            : (value) => setState(() => _semester = value),
                        validator: (value) =>
                            value == null ? 'Semester wajib dipilih' : null,
                      ),
                      const SizedBox(height: 32),
                      FilledButton(
                        onPressed: _isSaving ? null : _simpan,
                        child: _isSaving
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text('Menyimpan...'),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.save_rounded, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    _isEdit
                                        ? 'Simpan Perubahan'
                                        : 'Simpan Data',
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('Batal'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.10),
            AppColors.primaryLight.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.edit_note_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEdit
                      ? 'Perbarui data mahasiswa'
                      : 'Lengkapi data mahasiswa',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Data akan langsung disimpan ke database melalui REST API.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJenisKelamin() {
    return FormField<String>(
      initialValue: _jenisKelamin,
      validator: (value) =>
          value == null ? 'Jenis kelamin wajib dipilih' : null,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Jenis Kelamin',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _GenderOption(
                    label: 'Laki-laki',
                    icon: Icons.male_rounded,
                    selected: field.value == 'Laki-laki',
                    enabled: !_isSaving,
                    onTap: () {
                      setState(() => _jenisKelamin = 'Laki-laki');
                      field.didChange('Laki-laki');
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _GenderOption(
                    label: 'Perempuan',
                    icon: Icons.female_rounded,
                    selected: field.value == 'Perempuan',
                    enabled: !_isSaving,
                    onTap: () {
                      setState(() => _jenisKelamin = 'Perempuan');
                      field.didChange('Perempuan');
                    },
                  ),
                ),
              ],
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 8),
                child: Text(
                  field.errorText!,
                  style: const TextStyle(fontSize: 12, color: AppColors.danger),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GenderOption extends StatelessWidget {
  const _GenderOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.08)
          : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 22,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                size: 18,
                color: selected ? AppColors.primary : AppColors.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
