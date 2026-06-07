import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:btc_business/features/public/bloc/register_bloc.dart';
import 'package:btc_business/features/public/bloc/register_event.dart';
import 'package:btc_business/features/public/bloc/register_state.dart';
import 'package:btc_business/features/public/models/auth_models.dart';
import 'package:btc_business/features/public/repositories/auth_repository.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;

  // --- Step 1 — shared ---
  final _step1Key = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  // --- Step 1 — personal ---
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();

  // --- Step 1 — business ---
  final _businessNameCtrl = TextEditingController();
  final _domainCtrl = TextEditingController();
  final _ownerFirstCtrl = TextEditingController();
  final _ownerLastCtrl = TextEditingController();

  // --- Step 2 — email creation ---
  final _step2Key = GlobalKey<FormState>();
  final _emailNameCtrl = TextEditingController();
  final _emailPassCtrl = TextEditingController();

  // --- Styling Constants ---
  static const Color primaryGreen = Color(0xFF1B6B3A);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeIn = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
    );
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.05, 0.95, curve: Curves.easeOutCubic),
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _dobCtrl.dispose();
    _businessNameCtrl.dispose();
    _domainCtrl.dispose();
    _ownerFirstCtrl.dispose();
    _ownerLastCtrl.dispose();
    _emailNameCtrl.dispose();
    _emailPassCtrl.dispose();
    super.dispose();
  }

  void _submitStep1(BuildContext context, RegisterState state) {
    if (!_step1Key.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final request = RegisterRequest(
      mode: state.mode,
      username: _usernameCtrl.text.trim(),
      password: _passwordCtrl.text,
      // Personal
      firstName: state.isPersonal ? _firstNameCtrl.text.trim() : null,
      lastName: state.isPersonal ? _lastNameCtrl.text.trim() : null,
      dob: state.isPersonal && _dobCtrl.text.isNotEmpty
          ? _dobCtrl.text.trim()
          : null,
      // Business
      businessName: !state.isPersonal ? _businessNameCtrl.text.trim() : null,
      domain: !state.isPersonal ? _domainCtrl.text.trim() : null,
      ownerFirstName: !state.isPersonal ? _ownerFirstCtrl.text.trim() : null,
      ownerLastName: !state.isPersonal ? _ownerLastCtrl.text.trim() : null,
    );

    context.read<RegisterBloc>().add(RegisterSubmitted(request));
  }

  void _submitStep2(BuildContext context) {
    if (!_step2Key.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<RegisterBloc>().add(CreateEmailSubmitted(
          emailName: _emailNameCtrl.text.trim(),
          emailPassword: _emailPassCtrl.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegisterBloc(authRepository: AuthRepository()),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark, // Dark status bar icons for light mode
        child: Scaffold(
          backgroundColor: bg,
          body: BlocConsumer<RegisterBloc, RegisterState>(
            listener: (context, state) {
              if (state.isDone) {
                _showSuccessAndNavigate(context, state);
              }
              if ((state.status == RegisterStatus.registerFailure ||
                      state.status == RegisterStatus.emailFailure) &&
                  state.errorMessage != null) {
                _showError(context, state.errorMessage!);
              }
            },
            builder: (context, state) {
              return Stack(
                children: [
                  _buildBackground(),
                  SafeArea(
                    child: FadeTransition(
                      opacity: _fadeIn,
                      child: SlideTransition(
                        position: _slideUp,
                        child: Column(
                          children: [
                            _buildHeader(context),
                            _buildStepIndicator(state),
                            Expanded(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 400),
                                transitionBuilder: (child, anim) =>
                                    FadeTransition(
                                  opacity: anim,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0.06, 0),
                                      end: Offset.zero,
                                    ).animate(anim),
                                    child: child,
                                  ),
                                ),
                                child: state.isStepOneDone
                                    ? _buildStep2Form(context, state)
                                    : _buildStep1Form(context, state),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (state.isLoading) _buildLoadingOverlay(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [bg, Color(0xFFF1F5F9)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: _glowCircle(320, primaryGreen.withValues(alpha: 0.08)),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: _glowCircle(280, const Color(0xFF10B981).withValues(alpha: 0.06)),
          ),
        ],
      ),
    );
  }

  Widget _glowCircle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, Colors.transparent]),
        ),
      );

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          _GlassIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 14),
          // Custom Small Logo
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.015),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/CLIKS (7).png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Register',
                style: TextStyle(
                  color: textMain,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Set up your business terminal parameters',
                style: TextStyle(
                  color: textSub.withValues(alpha: 0.8),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(RegisterState state) {
    final step = state.isStepOneDone ? 2 : 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          _StepDot(number: 1, active: step >= 1, done: step > 1),
          _StepLine(filled: step > 1),
          _StepDot(number: 2, active: step >= 2, done: false),
        ],
      ),
    );
  }

  Widget _buildStep1Form(BuildContext context, RegisterState state) {
    return SingleChildScrollView(
      key: const ValueKey('step1'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Form(
              key: _step1Key,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Account Type Toggle ---
                  const _SectionLabel('ACCOUNT PROFILE TYPE'),
                  const SizedBox(height: 10),
                  _ModeToggle(
                    selected: state.mode,
                    onChanged: (m) =>
                        context.read<RegisterBloc>().add(RegisterModeChanged(m)),
                  ),
                  const SizedBox(height: 24),

                  // --- Shared Fields ---
                  const _SectionLabel('CREDENTIAL DETAILS'),
                  const SizedBox(height: 10),
                  _GlassField(
                    controller: _usernameCtrl,
                    label: 'Username',
                    hint: 'john_doe',
                    prefixIcon: Icons.alternate_email_rounded,
                    enabled: !state.isLoading,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Username is required';
                      if (v.trim().length < 3) return 'At least 3 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _GlassField(
                    controller: _passwordCtrl,
                    label: 'Password',
                    hint: '••••••••',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: !state.isPasswordVisible,
                    enabled: !state.isLoading,
                    suffixIcon: IconButton(
                      icon: Icon(
                        state.isPasswordVisible
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: textSub.withValues(alpha: 0.7),
                        size: 18,
                      ),
                      onPressed: () => context
                          .read<RegisterBloc>()
                          .add(const RegisterPasswordVisibilityToggled()),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Password is required';
                      if (v.length < 8) return 'At least 8 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // --- Personal / Business Fields ---
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: state.isPersonal
                        ? _buildPersonalFields(state)
                        : _buildBusinessFields(state),
                  ),
                  const SizedBox(height: 32),

                  // --- Continue Button ---
                  _GradientButton(
                    label: 'Continue Step',
                    icon: Icons.arrow_forward_rounded,
                    isLoading: state.isStepOneLoading,
                    onTap: () => _submitStep1(context, state),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: RichText(
                text: const TextSpan(
                  text: 'Already registered? ',
                  style: TextStyle(
                      color: textSub,
                      fontSize: 13,
                      fontWeight: FontWeight.w500),
                  children: [
                    TextSpan(
                      text: 'Sign In',
                      style: TextStyle(
                        color: primaryGreen,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalFields(RegisterState state) {
    return Column(
      key: const ValueKey('personal'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('PERSONAL INFORMATION'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _GlassField(
                controller: _firstNameCtrl,
                label: 'First Name',
                hint: 'John',
                prefixIcon: Icons.person_outline_rounded,
                enabled: !state.isLoading,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _GlassField(
                controller: _lastNameCtrl,
                label: 'Last Name',
                hint: 'Doe',
                prefixIcon: Icons.person_outline_rounded,
                enabled: !state.isLoading,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _GlassField(
          controller: _dobCtrl,
          label: 'Date of Birth (optional)',
          hint: 'YYYY-MM-DD',
          prefixIcon: Icons.cake_outlined,
          keyboardType: TextInputType.datetime,
          enabled: !state.isLoading,
        ),
      ],
    );
  }

  Widget _buildBusinessFields(RegisterState state) {
    return Column(
      key: const ValueKey('business'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('BUSINESS PROFILE DETAILS'),
        const SizedBox(height: 10),
        _GlassField(
          controller: _businessNameCtrl,
          label: 'Business Name',
          hint: 'Acme Corp',
          prefixIcon: Icons.business_rounded,
          enabled: !state.isLoading,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Business name is required' : null,
        ),
        const SizedBox(height: 16),
        _GlassField(
          controller: _domainCtrl,
          label: 'Domain',
          hint: 'acme',
          prefixIcon: Icons.language_rounded,
          enabled: !state.isLoading,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Domain is required' : null,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _GlassField(
                controller: _ownerFirstCtrl,
                label: 'Owner First',
                hint: 'Jane',
                prefixIcon: Icons.person_outline_rounded,
                enabled: !state.isLoading,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _GlassField(
                controller: _ownerLastCtrl,
                label: 'Owner Last',
                hint: 'Smith',
                prefixIcon: Icons.person_outline_rounded,
                enabled: !state.isLoading,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep2Form(BuildContext context, RegisterState state) {
    return SingleChildScrollView(
      key: const ValueKey('step2'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Form(
          key: _step2Key,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Success Banner ---
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: primaryGreen.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: primaryGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_rounded,
                          color: Colors.white, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Account Created!',
                            style: TextStyle(
                              color: textMain,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Now set up your @bnxmail.com email address',
                            style: TextStyle(
                              color: textSub.withValues(alpha: 0.9),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const _SectionLabel('BUSINESS EMAIL COORDINATES'),
              const SizedBox(height: 10),

              // --- Email Name ---
              _GlassFieldWithSuffix(
                controller: _emailNameCtrl,
                label: 'Email Name',
                hint: 'john',
                prefixIcon: Icons.email_outlined,
                suffix: '@bnxmail.com',
                enabled: !state.isLoading,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email name is required';
                  if (v.contains('@')) return 'Enter only the part before @';
                  if (v.trim().length < 2) return 'At least 2 characters';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _GlassField(
                controller: _emailPassCtrl,
                label: 'Email Password',
                hint: '••••••••',
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: !state.isEmailPasswordVisible,
                enabled: !state.isLoading,
                suffixIcon: IconButton(
                  icon: Icon(
                    state.isEmailPasswordVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: textSub.withValues(alpha: 0.7),
                    size: 18,
                  ),
                  onPressed: () => context
                      .read<RegisterBloc>()
                      .add(const RegisterEmailPasswordVisibilityToggled()),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Email password is required';
                  if (v.length < 6) return 'At least 6 characters';
                  return null;
                },
              ),
              const SizedBox(height: 32),
              _GradientButton(
                label: 'Create Email & Finish',
                icon: Icons.rocket_launch_rounded,
                isLoading: state.isStepTwoLoading,
                onTap: () => _submitStep2(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
                child: Text(message,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
          ],
        ),
        backgroundColor: const Color(0xFFDC2626),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ));
  }

  void _showSuccessAndNavigate(
      BuildContext context, RegisterState state) {
    final email = state.createdEmail?.email ?? '';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(
        children: [
          const Icon(Icons.check_circle_outline,
              color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Expanded(
              child: Text('Welcome! Email $email is ready.',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
        ],
      ),
      backgroundColor: primaryGreen,
      behavior: SnackBarBehavior.floating,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    ));
    Future.delayed(const Duration(seconds: 2), () {
      if (context.mounted) Navigator.of(context).pop(); // back to login
    });
  }

  Widget _buildLoadingOverlay() => const SizedBox.expand(
        child: ColoredBox(color: Colors.transparent),
      );
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF0F172A),
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  final AccountMode selected;
  final ValueChanged<AccountMode> onChanged;

  const _ModeToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Row(
        children: [
          _Tab(
            label: 'Personal',
            icon: Icons.person_rounded,
            active: selected == AccountMode.personal,
            onTap: () => onChanged(AccountMode.personal),
          ),
          _Tab(
            label: 'Business',
            icon: Icons.business_rounded,
            active: selected == AccountMode.business,
            onTap: () => onChanged(AccountMode.business),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _Tab(
      {required this.label,
      required this.icon,
      required this.active,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    colors: [Color(0xFF1B6B3A), Color(0xFF15803D)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(10),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: const Color(0xFF1B6B3A).withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16,
                  color: active
                      ? Colors.white
                      : const Color(0xFF64748B)),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: active
                      ? Colors.white
                      : const Color(0xFF64748B),
                  fontSize: 13,
                  fontWeight:
                      active ? FontWeight.w900 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  final int number;
  final bool active;
  final bool done;

  const _StepDot(
      {required this.number, required this.active, required this.done});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: active
            ? const LinearGradient(
                colors: [Color(0xFF1B6B3A), Color(0xFF15803D)])
            : null,
        color: active ? null : Colors.white,
        border: Border.all(
          color: active
              ? Colors.transparent
              : const Color(0xFFCBD5E1),
        ),
        boxShadow: [
          BoxShadow(
            color: active
                ? const Color(0xFF1B6B3A).withValues(alpha: 0.25)
                : Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: done
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
            : Text(
                '$number',
                style: TextStyle(
                  color: active
                      ? Colors.white
                      : const Color(0xFF64748B),
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
      ),
    );
  }
}

class _StepLine extends StatelessWidget {
  final bool filled;
  const _StepLine({required this.filled});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(1),
          gradient: filled
              ? const LinearGradient(
                  colors: [Color(0xFF1B6B3A), Color(0xFF15803D)])
              : null,
          color: filled ? null : const Color(0xFFCBD5E1),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _GlassIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.015),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon,
            color: const Color(0xFF0F172A), size: 16),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isLoading;
  final VoidCallback onTap;

  const _GradientButton({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        gradient: isLoading
            ? LinearGradient(colors: [
                const Color(0xFF1B6B3A).withValues(alpha: 0.5),
                const Color(0xFF15803D).withValues(alpha: 0.5),
              ])
            : const LinearGradient(
                colors: [Color(0xFF1B6B3A), Color(0xFF15803D)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: isLoading
            ? []
            : [
                BoxShadow(
                  color: const Color(0xFF1B6B3A).withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: isLoading ? null : onTap,
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(icon, color: Colors.white, size: 16),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _GlassField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final bool enabled;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  const _GlassField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.suffixIcon,
    this.validator,
  });

  @override
  State<_GlassField> createState() => _GlassFieldState();
}

class _GlassFieldState extends State<_GlassField> {
  final _focus = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() => _isFocused = _focus.hasFocus);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isFocused
                  ? const Color(0xFF1B6B3A)
                  : const Color(0xFFE2E8F0),
              width: _isFocused ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _isFocused
                    ? const Color(0xFF1B6B3A).withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.015),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focus,
            obscureText: widget.obscureText,
            enabled: widget.enabled,
            keyboardType: widget.keyboardType,
            validator: widget.validator,
            style: const TextStyle(
                color: Color(0xFF0F172A), fontSize: 14, fontWeight: FontWeight.w600),
            cursorColor: const Color(0xFF1B6B3A),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: TextStyle(
                  color: const Color(0xFF64748B).withValues(alpha: 0.5), fontSize: 13, fontWeight: FontWeight.w500),
              prefixIcon: Icon(widget.prefixIcon,
                  color: _isFocused
                      ? const Color(0xFF1B6B3A)
                      : const Color(0xFF64748B),
                  size: 18),
              suffixIcon: widget.suffixIcon,
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
              errorStyle:
                  const TextStyle(color: Color(0xFFB91C1C), fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassFieldWithSuffix extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final String suffix;
  final bool enabled;
  final String? Function(String?)? validator;

  const _GlassFieldWithSuffix({
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    required this.suffix,
    this.enabled = true,
    this.validator,
  });

  @override
  State<_GlassFieldWithSuffix> createState() => _GlassFieldWithSuffixState();
}

class _GlassFieldWithSuffixState extends State<_GlassFieldWithSuffix> {
  final _focus = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() => _isFocused = _focus.hasFocus);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isFocused
                  ? const Color(0xFF1B6B3A)
                  : const Color(0xFFE2E8F0),
              width: _isFocused ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _isFocused
                    ? const Color(0xFF1B6B3A).withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.015),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: widget.controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  validator: widget.validator,
                  style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 14,
                      fontWeight: FontWeight.w600),
                  cursorColor: const Color(0xFF1B6B3A),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: TextStyle(
                        color: const Color(0xFF64748B).withValues(alpha: 0.5),
                        fontSize: 13,
                        fontWeight: FontWeight.w500),
                    prefixIcon: Icon(widget.prefixIcon,
                        color: _isFocused
                            ? const Color(0xFF1B6B3A)
                            : const Color(0xFF64748B),
                        size: 18),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 14),
                    errorStyle: const TextStyle(
                        color: Color(0xFFB91C1C), fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: const Text(
                  '@bnxmail.com',
                  style: TextStyle(
                    color: Color(0xFF1B6B3A),
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
