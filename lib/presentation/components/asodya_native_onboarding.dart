import 'package:flutter/material.dart';

import '../../core/asodya_urls.dart';
import '../../core/theme/asodya_colors.dart';
import '../../core/theme/asodya_radius.dart';
import '../../core/theme/asodya_spacing.dart';
import '../../core/theme/asodya_theme.dart';
import '../../core/theme/asodya_theme_extension.dart';
import '../../domain/models/asodya_app_id.dart';
import '../../domain/models/asodya_cyber3d_catalog.dart';
import '../../domain/models/asodya_legal_consent.dart';
import '../../domain/models/asodya_shell_models.dart';
import '../../domain/services/legal_consent_service.dart';
import '../icons/asodya_icon.dart';
import '../icons/asodya_icons.dart';
import 'asodya_badge.dart';
import 'asodya_button.dart';
import 'asodya_card.dart';
import 'asodya_empty_state.dart';
import 'asodya_floating_avatar.dart';
import 'asodya_logo.dart';
import 'asodya_version_label.dart';

/// Native-only onboarding flow with branded app header, 3 skippable value
/// steps, and a mandatory Privacy Policy and Terms of Service acceptance gate
/// (`AS3.NATIVE.01`).
///
/// Intended strictly for native platforms (Android, iOS, Linux, macOS; never a
/// marketing landing page). Skipping info steps jumps directly to the mandatory
/// legal consent gate and never bypasses legal acceptance.
class AsodyaNativeOnboarding extends StatefulWidget {
  const AsodyaNativeOnboarding({
    super.key,
    required this.app,
    this.steps,
    this.legalConsentService,
    this.onContinue,
    this.onConsentAccepted,
    this.onOpenLegalUri,
    this.allowSkipInfoSteps = true,
    this.minimal3dMode,
    this.version,
    this.deployedAt,
    this.continueLabel = 'Continue',
    this.skipLabel = 'Skip',
    this.nextLabel = 'Next',
    this.backLabel = 'Back',
  });

  static const Key containerKey =
      ValueKey<String>('asodya_native_onboarding_container');
  static const Key logoKey =
      ValueKey<String>('asodya_native_onboarding_logo');
  static const Key skipButtonKey =
      ValueKey<String>('asodya_native_onboarding_skip');
  static const Key backButtonKey =
      ValueKey<String>('asodya_native_onboarding_back');
  static const Key nextButtonKey =
      ValueKey<String>('asodya_native_onboarding_next');
  static const Key legalStepKey =
      ValueKey<String>('asodya_native_onboarding_legal_step');
  static const Key privacyCheckboxKey =
      ValueKey<String>('asodya_native_onboarding_privacy_checkbox');
  static const Key termsCheckboxKey =
      ValueKey<String>('asodya_native_onboarding_terms_checkbox');
  static const Key privacyLinkKey =
      ValueKey<String>('asodya_native_onboarding_privacy_link');
  static const Key termsLinkKey =
      ValueKey<String>('asodya_native_onboarding_terms_link');
  static const Key continueButtonKey =
      ValueKey<String>('asodya_native_onboarding_continue');

  static Key stepIndicatorKey(int index) =>
      ValueKey<String>('asodya_native_onboarding_indicator_$index');

  /// Active Asodya application.
  final AsodyaAppId app;

  /// Optional custom intro steps. Defaults to 3 concise steps for [app].
  final List<AsodyaOnboardingStep>? steps;

  /// Optional [LegalConsentService] used to persist pre-login acceptance
  /// locally (`domain.legal::anon_acknowledged` + `synced: false`) before
  /// invoking [onConsentAccepted] and [onContinue].
  final LegalConsentService? legalConsentService;

  /// Callback invoked after mandatory legal acceptance is recorded.
  final VoidCallback? onContinue;

  /// Callback receiving the persisted [AsodyaLocalLegalConsent] record.
  final ValueChanged<AsodyaLocalLegalConsent>? onConsentAccepted;

  /// Callback invoked when the user taps the Privacy Policy or Terms of
  /// Service links (`https://asodya.com/privacy-policy` and
  /// `https://asodya.com/terms-of-service`).
  final AsodyaUriCallback? onOpenLegalUri;

  /// Allows skipping the 3 intro steps directly to the mandatory legal gate.
  final bool allowSkipInfoSteps;

  /// Optional override for `minimal3dMode`.
  final bool? minimal3dMode;

  /// Optional single-line version display string (Rule 29).
  final String? version;

  /// Optional single-line deployment timestamp (Rule 29).
  final DateTime? deployedAt;

  final String continueLabel;
  final String skipLabel;
  final String nextLabel;
  final String backLabel;

  /// Builds 3 concise default steps for [app] obeying ASD-STE100 and Rule 30.
  static List<AsodyaOnboardingStep> defaultStepsFor(AsodyaAppId app) {
    final String name = app.displayName;
    return <AsodyaOnboardingStep>[
      AsodyaOnboardingStep(
        badgeLabel: 'Step 1 of 3',
        title: 'Welcome to $name',
        description:
            'Keep your work organized in one calm workspace built for daily use.',
        visualState: AsodyaVisualState.welcome,
        icon: AsodyaIcons.spark,
      ),
      const AsodyaOnboardingStep(
        badgeLabel: 'Step 2 of 3',
        title: 'Sync across your devices',
        description:
            'Sign in once with your Asodya account to access your work on web and native devices.',
        visualState: AsodyaVisualState.documents,
        icon: AsodyaIcons.deviceAll,
      ),
      const AsodyaOnboardingStep(
        badgeLabel: 'Step 3 of 3',
        title: 'Stay private and in control',
        description:
            'Your preferences, avatar, and legal consent stay synchronized across Asodya apps.',
        visualState: AsodyaVisualState.security,
        icon: AsodyaIcons.shield,
      ),
    ];
  }

  @override
  State<AsodyaNativeOnboarding> createState() => _AsodyaNativeOnboardingState();
}

class _AsodyaNativeOnboardingState extends State<AsodyaNativeOnboarding> {
  int _currentIndex = 0;
  bool _acceptedPrivacy = false;
  bool _acceptedTerms = false;
  bool _submitting = false;
  String? _errorMessage;

  List<AsodyaOnboardingStep> get _steps {
    final List<AsodyaOnboardingStep>? provided = widget.steps;
    if (provided != null && provided.isNotEmpty) {
      return provided;
    }
    return AsodyaNativeOnboarding.defaultStepsFor(widget.app);
  }

  int get _legalStepIndex => _steps.length;
  int get _totalSteps => _steps.length + 1;
  bool get _isOnLegalStep => _currentIndex >= _legalStepIndex;
  bool get _canContinue =>
      _acceptedPrivacy && _acceptedTerms && !_submitting;

  void _goToStep(int index) {
    final int clamped = index.clamp(0, _legalStepIndex);
    if (_currentIndex != clamped) {
      setState(() {
        _currentIndex = clamped;
        _errorMessage = null;
      });
    }
  }

  void _skipToLegalGate() {
    _goToStep(_legalStepIndex);
  }

  Future<void> _submitLegalAcceptance() async {
    if (!_canContinue) {
      return;
    }
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      final AsodyaLocalLegalConsent consent;
      if (widget.legalConsentService != null) {
        consent = await widget.legalConsentService!.recordPreLoginAcceptance(
          termsOfService: true,
          privacyPolicy: true,
        );
      } else {
        consent = AsodyaLocalLegalConsent(
          anonAcknowledged: true,
          termsOfService: true,
          privacyPolicy: true,
          synced: false,
          acceptedAt: DateTime.now().toUtc(),
        );
      }
      if (!mounted) {
        return;
      }
      setState(() => _submitting = false);
      widget.onConsentAccepted?.call(consent);
      widget.onContinue?.call();
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        _errorMessage =
            'Could not save your legal consent locally. Try again.';
      });
    }
  }

  Widget _buildStepVisual(
    BuildContext context,
    AsodyaOnboardingStep step,
    AsodyaThemeExtension ext,
    double availableWidth,
  ) {
    if (step.visual != null) {
      return step.visual!;
    }

    final AsodyaCyber3dTheme? cyberTheme =
        Theme.of(context).extension<AsodyaCyber3dTheme>();
    final bool effectiveMinimal3d = widget.minimal3dMode ??
        AsodyaTheme.isMinimal3dMode(context) ||
            (cyberTheme?.minimal3dMode ?? false);

    if (!effectiveMinimal3d && step.visualState != null) {
      if (availableWidth >= AsodyaCyber3dCatalog.heroBreakpoint) {
        return AsodyaFloatingAvatar.forState(
          state: step.visualState!,
          height: 184,
        );
      }
      final AsodyaCyber3dAssetRef iconRef = AsodyaCyber3dCatalog.resolveIcon(
        step.visualState!,
        brightness: ext.brightness,
        preferPrismInDark: cyberTheme?.preferPrismIconsInDark ?? false,
      );
      return Semantics(
        image: true,
        label: iconRef.semanticLabel,
        child: SizedBox(
          width: 96,
          height: 96,
          child: Image.asset(
            iconRef.assetPath,
            package: iconRef.packageName,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
        ),
      );
    }

    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: ext.colors.surfaceL2,
        borderRadius: AsodyaRadius.cardBorder,
        border: Border.all(color: ext.colors.border),
      ),
      alignment: Alignment.center,
      child: AsodyaIcon(
        step.icon ?? AsodyaIcons.spark,
        size: 30,
        color: ext.colors.brandPurple,
      ),
    );
  }

  Widget _buildIntroStep(
    BuildContext context,
    AsodyaThemeExtension ext,
    double availableWidth,
  ) {
    final AsodyaOnboardingStep step = _steps[_currentIndex];
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String badgeText =
        step.badgeLabel ?? 'Step ${_currentIndex + 1} of ${_steps.length}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        _buildStepVisual(context, step, ext, availableWidth),
        const SizedBox(height: AsodyaSpacing.xl),
        AsodyaBadge(
          label: badgeText,
          tone: AsodyaBadgeTone.info,
          accentEdge: AsodyaAccentEdge.left,
        ),
        const SizedBox(height: AsodyaSpacing.md),
        Text(
          step.title,
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: AsodyaSpacing.sm),
        Text(
          step.description,
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(
            color: tokens.inkMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildLegalGateStep(
    BuildContext context,
    AsodyaThemeExtension ext,
  ) {
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      key: AsodyaNativeOnboarding.legalStepKey,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: AsodyaLogo(widget.app, size: 52),
        ),
        const SizedBox(height: AsodyaSpacing.lg),
        Text(
          'Review and accept legal terms',
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: AsodyaSpacing.sm),
        Text(
          'Accept the Privacy Policy and Terms of Service before continuing to ${widget.app.displayName}.',
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(
            color: tokens.inkMuted,
          ),
        ),
        const SizedBox(height: AsodyaSpacing.xl),
        _LegalConsentCheckTile(
          checkboxKey: AsodyaNativeOnboarding.privacyCheckboxKey,
          linkKey: AsodyaNativeOnboarding.privacyLinkKey,
          checked: _acceptedPrivacy,
          title: 'I accept the Privacy Policy',
          subtitle: AsodyaUrls.privacyPolicyUri.toString(),
          linkLabel: 'Read Privacy Policy',
          onChanged: _submitting
              ? null
              : (bool value) => setState(() => _acceptedPrivacy = value),
          onOpenLink: () =>
              widget.onOpenLegalUri?.call(AsodyaUrls.privacyPolicyUri),
        ),
        const SizedBox(height: AsodyaSpacing.md),
        _LegalConsentCheckTile(
          checkboxKey: AsodyaNativeOnboarding.termsCheckboxKey,
          linkKey: AsodyaNativeOnboarding.termsLinkKey,
          checked: _acceptedTerms,
          title: 'I accept the Terms of Service',
          subtitle: AsodyaUrls.termsOfServiceUri.toString(),
          linkLabel: 'Read Terms of Service',
          onChanged: _submitting
              ? null
              : (bool value) => setState(() => _acceptedTerms = value),
          onOpenLink: () =>
              widget.onOpenLegalUri?.call(AsodyaUrls.termsOfServiceUri),
        ),
        if (_errorMessage != null) ...<Widget>[
          const SizedBox(height: AsodyaSpacing.md),
          AsodyaBadge(
            label: _errorMessage!,
            tone: AsodyaBadgeTone.danger,
            accentEdge: AsodyaAccentEdge.left,
          ),
        ],
      ],
    );
  }

  Widget _buildStepIndicators(AsodyaThemeExtension ext) {
    final AsodyaColorTokens tokens = ext.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int index = 0; index < _totalSteps; index++) ...<Widget>[
          AnimatedContainer(
            key: AsodyaNativeOnboarding.stepIndicatorKey(index),
            duration: ext.motion.effectiveFast,
            curve: ext.motion.standardCurve,
            width: index == _currentIndex ? 28 : 8,
            height: 6,
            decoration: BoxDecoration(
              color: index == _currentIndex
                  ? tokens.brandPurple
                  : (index < _currentIndex
                      ? tokens.brandCyan
                      : tokens.border),
              borderRadius: BorderRadius.circular(AsodyaRadius.tag),
            ),
          ),
          if (index < _totalSteps - 1) const SizedBox(width: AsodyaSpacing.sm),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double viewportWidth = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : MediaQuery.sizeOf(context).width;
            final double contentWidth =
                viewportWidth.clamp(0.0, AsodyaSpacing.formMaxWidth);

            return Center(
              child: ConstrainedBox(
                key: AsodyaNativeOnboarding.containerKey,
                constraints: const BoxConstraints(
                  maxWidth: AsodyaSpacing.formMaxWidth,
                ),
                child: Column(
                  children: <Widget>[
                    // Top bar: Branded Logo + Name on left, Skip on right (hidden on legal gate).
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AsodyaSpacing.lg,
                        AsodyaSpacing.md,
                        AsodyaSpacing.lg,
                        AsodyaSpacing.sm,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Row(
                            key: AsodyaNativeOnboarding.logoKey,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              AsodyaLogo(widget.app, size: 32),
                              const SizedBox(width: AsodyaSpacing.sm),
                              Text(
                                widget.app.displayName,
                                style: textTheme.titleLarge?.copyWith(
                                  color: tokens.inkPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          if (widget.allowSkipInfoSteps && !_isOnLegalStep)
                            AsodyaButton(
                              key: AsodyaNativeOnboarding.skipButtonKey,
                              label: widget.skipLabel,
                              variant: AsodyaButtonVariant.ghost,
                              size: AsodyaButtonSize.small,
                              onPressed: _skipToLegalGate,
                            ),
                        ],
                      ),
                    ),
                    // Main scrollable step content.
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AsodyaSpacing.xl,
                            vertical: AsodyaSpacing.lg,
                          ),
                          child: _isOnLegalStep
                              ? _buildLegalGateStep(context, ext)
                              : _buildIntroStep(context, ext, contentWidth),
                        ),
                      ),
                    ),
                    // Bottom progress indicator and step controls.
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AsodyaSpacing.xl,
                        AsodyaSpacing.sm,
                        AsodyaSpacing.xl,
                        AsodyaSpacing.lg,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _buildStepIndicators(ext),
                          const SizedBox(height: AsodyaSpacing.lg),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              if (_currentIndex > 0)
                                AsodyaButton(
                                  key: AsodyaNativeOnboarding.backButtonKey,
                                  label: widget.backLabel,
                                  variant: AsodyaButtonVariant.secondary,
                                  leading: const AsodyaIcon(
                                    AsodyaIcons.arrowLeft,
                                    size: 16,
                                  ),
                                  onPressed: _submitting
                                      ? null
                                      : () => _goToStep(_currentIndex - 1),
                                )
                              else
                                const SizedBox.shrink(),
                              if (_isOnLegalStep)
                                AsodyaButton(
                                  key: AsodyaNativeOnboarding.continueButtonKey,
                                  label: widget.continueLabel,
                                  variant: AsodyaButtonVariant.primary,
                                  loading: _submitting,
                                  trailing: const AsodyaIcon(
                                    AsodyaIcons.arrowRight,
                                    size: 16,
                                  ),
                                  onPressed: _canContinue
                                      ? _submitLegalAcceptance
                                      : null,
                                )
                              else
                                AsodyaButton(
                                  key: AsodyaNativeOnboarding.nextButtonKey,
                                  label: widget.nextLabel,
                                  variant: AsodyaButtonVariant.primary,
                                  trailing: const AsodyaIcon(
                                    AsodyaIcons.arrowRight,
                                    size: 16,
                                  ),
                                  onPressed: () => _goToStep(_currentIndex + 1),
                                ),
                            ],
                          ),
                          if (widget.version != null &&
                              widget.deployedAt != null) ...<Widget>[
                            const SizedBox(height: AsodyaSpacing.md),
                            AsodyaVersionLabel(
                              version: widget.version!,
                              deployedAt: widget.deployedAt!,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LegalConsentCheckTile extends StatelessWidget {
  const _LegalConsentCheckTile({
    required this.checkboxKey,
    required this.linkKey,
    required this.checked,
    required this.title,
    required this.subtitle,
    required this.linkLabel,
    required this.onChanged,
    required this.onOpenLink,
  });

  final Key checkboxKey;
  final Key linkKey;
  final bool checked;
  final String title;
  final String subtitle;
  final String linkLabel;
  final ValueChanged<bool>? onChanged;
  final VoidCallback onOpenLink;

  @override
  Widget build(BuildContext context) {
    final AsodyaThemeExtension ext = AsodyaThemeExtension.of(context);
    final AsodyaColorTokens tokens = ext.colors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return AsodyaCard(
      maxWidth: null,
      accentEdge: AsodyaAccentEdge.left,
      accentColor: checked ? tokens.brandGreen : tokens.brandPurple,
      padding: const EdgeInsets.all(AsodyaSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Checkbox(
            key: checkboxKey,
            value: checked,
            activeColor: tokens.brandPurple,
            checkColor: tokens.onBrandPurple,
            side: BorderSide(color: tokens.border, width: 1.5),
            onChanged: onChanged == null
                ? null
                : (bool? next) => onChanged!(next ?? false),
          ),
          const SizedBox(width: AsodyaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onChanged == null ? null : () => onChanged!(!checked),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      title,
                      style: textTheme.titleSmall?.copyWith(
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AsodyaSpacing.xs),
                InkWell(
                  key: linkKey,
                  onTap: onOpenLink,
                  borderRadius: AsodyaRadius.tagBorder,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            linkLabel,
                            style: textTheme.labelMedium?.copyWith(
                              color: tokens.brandCyan,
                              decoration: TextDecoration.underline,
                              decorationColor: tokens.brandCyan,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        AsodyaIcon(
                          AsodyaIcons.externalLink,
                          size: 13,
                          color: tokens.brandCyan,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
