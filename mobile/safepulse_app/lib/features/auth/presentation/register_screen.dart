// ignore_for_file: curly_braces_in_flow_control_structures
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/auth_and_core_dtos.dart';
import '../../../core/network/problem_details_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/safepulse_colors.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/safepulse_logo.dart';
import '../../../l10n/app_localizations.dart';
import 'chronic_condition_logic.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();

  List<String> _selectedConditions = ['none'];
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _errorMessage;

  static const _fallbackCatalog = [
    ChronicConditionDto(code: 'none', nameAr: 'لا يوجد', nameEn: 'None'),
    ChronicConditionDto(
      code: 'diabetes_t2',
      nameAr: 'السكري - نوع 2',
      nameEn: 'Type 2 Diabetes',
    ),
    ChronicConditionDto(
      code: 'hypertension',
      nameAr: 'ضغط الدم',
      nameEn: 'Hypertension',
    ),
    ChronicConditionDto(code: 'asthma', nameAr: 'ربو', nameEn: 'Asthma'),
    ChronicConditionDto(
      code: 'heart_disease',
      nameAr: 'أمراض القلب',
      nameEn: 'Heart Disease',
    ),
    ChronicConditionDto(
      code: 'kidney_disease',
      nameAr: 'أمراض الكلى',
      nameEn: 'Kidney Disease',
    ),
    ChronicConditionDto(code: 'other', nameAr: 'أخرى', nameEn: 'Other'),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!ChronicConditionLogic.isValidSelection(_selectedConditions)) {
      setState(
        () => _errorMessage = 'لا يمكن اختيار "لا يوجد" مع أمراض مزمنة أخرى.',
      );
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final lang = ref.read(localeProvider).languageCode;
      await ref
          .read(authStateProvider.notifier)
          .register(
            fullName: _nameCtrl.text,
            email: _emailCtrl.text,
            password: _passwordCtrl.text,
            age: int.parse(_ageCtrl.text.trim()),
            preferredLanguage: lang,
            chronicConditionCodes: _selectedConditions,
          );
      if (mounted) {
        context.go('/lab-upload?onboarding=1');
      }
    } on ProblemDetailsException catch (e) {
      setState(() => _errorMessage = e.message);
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = ref.watch(localeProvider).languageCode;
    final catalogAsync = ref.watch(chronicConditionsCatalogProvider);
    final catalog = catalogAsync.asData?.value ?? _fallbackCatalog;

    return Scaffold(
      body: SafePulseBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SafePulseBrandHeader(subtitle: l10n.brandTagline),
                    IconButton(
                      onPressed: () => context.go('/welcome'),
                      icon: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.registerTitle,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.registerSubtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: SafePulseColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                if (_errorMessage != null) ...[
                  GlassCard(
                    backgroundColor: SafePulseColors.statusCritical.withValues(
                      alpha: 0.16,
                    ),
                    borderColor: SafePulseColors.statusCritical,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: SafePulseColors.statusCritical,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _nameCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.fullNameLabel,
                    hintText: l10n.fullNameHint,
                    prefixIcon: const Icon(
                      Icons.person_outline_rounded,
                      color: SafePulseColors.primaryMint,
                    ),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.fullNameLabel
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.emailLabel,
                    hintText: l10n.emailHint,
                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      color: SafePulseColors.primaryMint,
                    ),
                  ),
                  validator: (v) {
                    if (v == null || !v.contains('@')) return l10n.emailLabel;
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.passwordLabel,
                    hintText: l10n.passwordHint,
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded,
                      color: SafePulseColors.primaryMint,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.length < 8) ? l10n.passwordHint : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.ageLabel,
                    hintText: l10n.ageHint,
                    suffixText: l10n.ageUnit,
                    prefixIcon: const Icon(
                      Icons.cake_outlined,
                      color: SafePulseColors.primaryMint,
                    ),
                  ),
                  validator: (v) {
                    final parsed = int.tryParse((v ?? '').trim());
                    if (parsed == null || parsed < 1 || parsed > 120)
                      return l10n.ageHint;
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.chronicQuestion,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.chronicHint,
                  style: const TextStyle(
                    fontSize: 12,
                    color: SafePulseColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: catalog.map((item) {
                    final selected = _selectedConditions.contains(item.code);
                    return FilterChip(
                      selected: selected,
                      label: Text(item.localizedName(lang)),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      selectedColor: SafePulseColors.primaryMint.withValues(
                        alpha: 0.24,
                      ),
                      backgroundColor: SafePulseColors.surfaceCard,
                      checkmarkColor: SafePulseColors.primaryMint,
                      side: BorderSide(
                        color: selected
                            ? SafePulseColors.primaryMint
                            : SafePulseColors.glassBorder,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _selectedConditions =
                              ChronicConditionLogic.toggleSelection(
                                _selectedConditions,
                                item.code,
                              );
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),
                MintGradientButton(
                  label: l10n.next,
                  icon: Icons.arrow_forward_rounded,
                  isLoading: _submitting,
                  onPressed: _submit,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.go('/login'),
                  style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
                  child: Text(
                    l10n.loginCta,
                    style: const TextStyle(
                      color: SafePulseColors.secondaryAqua,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 16,
                      color: SafePulseColors.primaryMint,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.encryptedFooter,
                      style: const TextStyle(
                        fontSize: 12,
                        color: SafePulseColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
