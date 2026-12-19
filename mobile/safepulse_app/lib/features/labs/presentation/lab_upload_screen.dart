import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/models/auth_and_core_dtos.dart';
import '../../../core/network/problem_details_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/safepulse_colors.dart';
import '../../../core/theme/safepulse_theme.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/safepulse_logo.dart';
import '../../../l10n/app_localizations.dart';

class LabUploadScreen extends ConsumerStatefulWidget {
  const LabUploadScreen({super.key, this.fromOnboarding = false});

  final bool fromOnboarding;

  @override
  ConsumerState<LabUploadScreen> createState() => _LabUploadScreenState();
}

class _LabUploadScreenState extends ConsumerState<LabUploadScreen> {
  static const int _maxBytes = 10 * 1024 * 1024;
  static const _allowedExts = {'pdf', 'jpg', 'jpeg', 'png'};

  final ImagePicker _imagePicker = ImagePicker();

  Uint8List? _selectedBytes;
  String? _selectedFileName;
  bool _uploading = false;
  String? _errorMessage;
  LabReportDetailDto? _uploadedReport;

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _errorMessage = null);
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: source,
        imageQuality: 90,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      _acceptFile(file.name, bytes);
    } on PlatformException catch (e) {
      _showFriendlyCameraError(e.message);
    } on UnsupportedError {
      _showFriendlyCameraError(null);
    } catch (_) {
      _showFriendlyCameraError(null);
    }
  }

  Future<void> _pickPdf() async {
    setState(() => _errorMessage = null);
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (files.isEmpty) return;
      final picked = files.first;
      final bytes = await picked.xFile.readAsBytes();
      _acceptFile(picked.name, bytes);
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    }
  }

  void _acceptFile(String fileName, Uint8List bytes) {
    final ext = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : '';
    if (!_allowedExts.contains(ext)) {
      setState(() => _errorMessage = 'الصيغ المدعومة فقط: PDF, JPG, PNG.');
      return;
    }
    if (bytes.isEmpty || bytes.length > _maxBytes) {
      setState(
        () => _errorMessage =
            'حجم الملف يجب أن يكون أقل من أو يساوي 10 ميجابايت.',
      );
      return;
    }
    setState(() {
      _selectedFileName = fileName;
      _selectedBytes = bytes;
      _errorMessage = null;
    });
  }

  void _showFriendlyCameraError(String? detail) {
    if (!mounted) return;
    final msg = detail?.isNotEmpty == true
        ? 'الكاميرا غير متاحة على هذا الجهاز حالياً ($detail). يمكنك استخدام المعرض أو ملف PDF.'
        : 'الكاميرا غير متاحة على هذا الجهاز حالياً. يمكنك استخدام المعرض أو ملف PDF.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _upload() async {
    if (_selectedBytes == null || _selectedFileName == null) {
      setState(() => _errorMessage = 'يرجى اختيار ملف أولاً.');
      return;
    }

    setState(() {
      _uploading = true;
      _errorMessage = null;
    });

    try {
      final report = await ref
          .read(authRepositoryProvider)
          .uploadLabReport(
            bytes: _selectedBytes!,
            fileName: _selectedFileName!,
          );
      if (mounted) {
        setState(() => _uploadedReport = report);
      }
    } on ProblemDetailsException catch (e) {
      setState(() => _errorMessage = e.message);
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  Future<void> _finishFlow() async {
    if (widget.fromOnboarding) {
      try {
        await ref.read(authStateProvider.notifier).completeOnboarding();
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'تعذر تأكيد إنهاء الإعداد. تحقق من الاتصال بالخادم ثم حاول مرة أخرى.',
              ),
            ),
          );
        }
        return;
      }
      if (mounted) {
        context.go('/home');
      }
    } else if (mounted) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/profile');
      }
    }
  }

  void _showMetricsSheet(LabReportDetailDto report) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SafePulseColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: SafePulseColors.textSecondary.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    report.labName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (report.isDemoParsed)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: SafePulseColors.secondaryAqua.withValues(
                        alpha: 0.16,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: SafePulseColors.secondaryAqua),
                    ),
                    child: Text(
                      l10n.demoParsedBadge,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: SafePulseColors.secondaryAqua,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              report.title,
              style: const TextStyle(
                fontSize: 13,
                color: SafePulseColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ...report.metrics.map(
              (m) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: SafePulseColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: SafePulseColors.glassBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.nameAr,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'النطاق المرجعي: ${m.referenceRange}',
                            style: SafePulseTheme.tabularNumber(
                              const TextStyle(
                                fontSize: 12,
                                color: SafePulseColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${m.valueText} ${m.unit}',
                      style: SafePulseTheme.tabularNumber(
                        TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: m.isAbnormal
                              ? SafePulseColors.statusCaution
                              : SafePulseColors.primaryMint,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_uploadedReport != null) {
      return _buildSuccessView(l10n, _uploadedReport!);
    }
    return _buildPickerView(l10n);
  }

  Widget _buildPickerView(AppLocalizations l10n) {
    return Scaffold(
      body: SafePulseBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SafePulseBrandHeader(subtitle: l10n.brandSubtitle),
                  if (widget.fromOnboarding)
                    TextButton(
                      onPressed: _finishFlow,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                      ),
                      child: Text(l10n.skip),
                    )
                  else
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                l10n.uploadLabTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.uploadLabSubtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: SafePulseColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              _UploadOptionCard(
                icon: Icons.camera_alt_rounded,
                title: l10n.uploadFromCamera,
                subtitle: l10n.uploadFromCameraDesc,
                accent: SafePulseColors.primaryMint,
                onTap: () => _pickImage(ImageSource.camera),
              ),
              const SizedBox(height: 12),
              _UploadOptionCard(
                icon: Icons.photo_library_rounded,
                title: l10n.uploadFromGallery,
                subtitle: l10n.uploadFromGalleryDesc,
                accent: SafePulseColors.secondaryAqua,
                onTap: () => _pickImage(ImageSource.gallery),
              ),
              const SizedBox(height: 12),
              _UploadOptionCard(
                icon: Icons.picture_as_pdf_rounded,
                title: l10n.uploadFromPdf,
                subtitle: l10n.uploadFromPdfDesc,
                accent: SafePulseColors.primaryEmerald,
                onTap: _pickPdf,
              ),
              const SizedBox(height: 16),
              if (_selectedFileName != null) ...[
                GlassCard(
                  borderColor: SafePulseColors.primaryMint,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.insert_drive_file_rounded,
                        color: SafePulseColors.primaryMint,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedFileName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${(_selectedBytes!.length / 1024).toStringAsFixed(1)} KB',
                              style: SafePulseTheme.tabularNumber(
                                const TextStyle(
                                  fontSize: 12,
                                  color: SafePulseColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() {
                          _selectedFileName = null;
                          _selectedBytes = null;
                        }),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (_errorMessage != null) ...[
                GlassCard(
                  backgroundColor: SafePulseColors.statusCritical.withValues(
                    alpha: 0.16,
                  ),
                  borderColor: SafePulseColors.statusCritical,
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              GlassCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                borderRadius: 14,
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      size: 18,
                      color: SafePulseColors.primaryMint,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.uploadLimitNote,
                        style: const TextStyle(
                          fontSize: 12,
                          color: SafePulseColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              MintGradientButton(
                label: l10n.uploadSubmit,
                icon: Icons.cloud_upload_rounded,
                isLoading: _uploading,
                onPressed: _selectedBytes != null ? _upload : null,
              ),
              if (widget.fromOnboarding) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _finishFlow,
                  style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
                  child: Text(l10n.uploadSkipNow),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessView(AppLocalizations l10n, LabReportDetailDto report) {
    final sizeKb = (report.fileSizeBytes / 1024).toStringAsFixed(1);
    return Scaffold(
      body: SafePulseBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SafePulseBrandHeader(subtitle: l10n.brandHeroPromise),
                  IconButton(
                    onPressed: _finishFlow,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.7, end: 1.0),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SafePulseColors.primaryButtonGradient,
                      boxShadow: [
                        BoxShadow(
                          color: SafePulseColors.primaryMint.withValues(
                            alpha: 0.4,
                          ),
                          blurRadius: 28,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 60,
                      color: SafePulseColors.textDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.uploadSuccessTitle,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.uploadSuccessSubtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: SafePulseColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: SafePulseColors.primaryMint.withValues(
                              alpha: 0.16,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.description_rounded,
                            color: SafePulseColors.primaryMint,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                report.originalFileName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                '$sizeKb KB • ${report.labName}',
                                style: SafePulseTheme.tabularNumber(
                                  const TextStyle(
                                    fontSize: 12,
                                    color: SafePulseColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.check_circle_rounded,
                          color: SafePulseColors.statusHealthy,
                        ),
                      ],
                    ),
                    if (report.isDemoParsed) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: SafePulseColors.secondaryAqua.withValues(
                            alpha: 0.15,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: SafePulseColors.secondaryAqua.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                        child: Text(
                          l10n.demoParsedBadge,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: SafePulseColors.secondaryAqua,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              MintGradientButton(
                label: l10n.done,
                icon: Icons.check_rounded,
                onPressed: _finishFlow,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showMetricsSheet(report),
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: Text(l10n.viewFile),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextButton(
                      onPressed: () => setState(() {
                        _uploadedReport = null;
                        _selectedBytes = null;
                        _selectedFileName = null;
                      }),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 52),
                      ),
                      child: Text(l10n.uploadAnother),
                    ),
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

class _UploadOptionCard extends StatelessWidget {
  const _UploadOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: accent.withValues(alpha: 0.45)),
            ),
            child: Icon(icon, color: accent, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: SafePulseColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: SafePulseColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
