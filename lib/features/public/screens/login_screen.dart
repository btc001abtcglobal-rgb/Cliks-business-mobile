import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:btc_business/features/public/bloc/login_bloc.dart';
import 'package:btc_business/features/public/bloc/login_event.dart';
import 'package:btc_business/features/public/bloc/login_state.dart';
import 'package:btc_business/features/public/repositories/auth_repository.dart';
import 'package:btc_business/features/public/screens/register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _passwordVisible = false;
  late AnimationController _btnAnimationController;

  static const Color brandColor = Color(0xFF1B6B3A); // Forest Green
  static const Color brandAccent = Color(0xFF059669); // Emerald Green
  static const Color textMain = Color(0xFF064E3B);
  static const Color textSub = Color(0xFF475569);

  @override
  void initState() {
    super.initState();
    _btnAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      lowerBound: 0.0,
      upperBound: 0.1,
    );
  }

  @override
  void dispose() {
    _btnAnimationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    context.read<LoginBloc>().add(LoginSubmitted(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final scale = 1 - _btnAnimationController.value;
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    // Dynamic adaptive sizing for fluid responsiveness
    final double logoSize = screenHeight < 680 ? 80.0 : 90.0;
    final double topSpacing = screenHeight * 0.05;
    final double middleSpacing = screenHeight * 0.035;
    final double paddingHorizontal = screenWidth < 360 ? 20.0 : 28.0;

    return BlocProvider(
      create: (_) => LoginBloc(authRepository: AuthRepository()),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: BlocConsumer<LoginBloc, LoginState>(
            listener: (context, state) {
              if (state.isSuccess) {
                Navigator.of(context).pushReplacementNamed('/home');
              }
              if (state.isFailure && state.errorMessage != null) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.white, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              state.errorMessage!,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: const Color(0xFFDC2626),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.all(16),
                      duration: const Duration(seconds: 4),
                    ),
                  );
              }
            },
            builder: (context, state) {
              return Stack(
                children: [
                  // 1. Frosted premium organic gradient background with blobs
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFFAFAF9), Color(0xFFECFDF5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),

                  // Green Blobs
                  Positioned(
                    top: -120,
                    right: -80,
                    child: Container(
                      width: 300,
                      height: 300,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: brandAccent.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -80,
                    left: -100,
                    child: Container(
                      width: 350,
                      height: 350,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: brandColor.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    top: screenHeight * 0.4,
                    left: -150,
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF60A5FA).withValues(alpha: 0.05),
                      ),
                    ),
                  ),

                  // Smooth blur overlay
                  Positioned.fill(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                      child: const SizedBox.shrink(),
                    ),
                  ),

                  // 2. Main content container
                  SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: paddingHorizontal, vertical: 16.0),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(height: topSpacing),

                              // Brand Logo inside custom white shadow ring
                              Center(
                                child: Hero(
                                  tag: 'app_logo',
                                  child: Container(
                                    width: logoSize,
                                    height: logoSize,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: brandColor.withValues(alpha: 0.1),
                                          blurRadius: 24,
                                          spreadRadius: 4,
                                        ),
                                      ],
                                    ),
                                    padding: const EdgeInsets.all(3),
                                    child: ClipOval(
                                      child: Image.asset(
                                        'assets/images/CLIKS (7).png',
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Header Titles
                              Text(
                                'Welcome Back!',
                                style: TextStyle(
                                  color: textMain,
                                  fontWeight: FontWeight.w900,
                                  fontSize: screenWidth < 360 ? 26 : 30,
                                  letterSpacing: -0.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Sign in to your business terminal parameter',
                                style: TextStyle(
                                  color: textSub,
                                  fontSize: screenWidth < 360 ? 13 : 15,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              SizedBox(height: middleSpacing),

                              // Dynamic Form Fields with original btc input decorations
                              _buildInputField(
                                controller: _emailController,
                                focusNode: _emailFocus,
                                label: 'Email Address',
                                icon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                enabled: !state.isLoading,
                                onSubmitted: (_) => FocusScope.of(context).requestFocus(_passwordFocus),
                              ),

                              const SizedBox(height: 18),

                              _buildInputField(
                                controller: _passwordController,
                                focusNode: _passwordFocus,
                                label: 'Password',
                                icon: Icons.lock_outline_rounded,
                                isPassword: true,
                                enabled: !state.isLoading,
                                onSubmitted: (_) => _submit(context),
                              ),

                              const SizedBox(height: 8),

                              // Forgot password link
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (dialogCtx) => AlertDialog(
                                        title: const Text("Password Recovery Unavailable", style: TextStyle(fontWeight: FontWeight.w900)),
                                        content: const Text("Password recovery is currently unavailable. Please contact system support admin details to verify credentials."),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(dialogCtx),
                                            child: const Text("Okay"),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    'Forgot password?',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: brandColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: middleSpacing),

                              // Dynamic Tap scale action button
                              state.isLoading
                                  ? const Center(
                                      child: CircularProgressIndicator(
                                        color: brandColor,
                                        strokeWidth: 3,
                                      ),
                                    )
                                  : GestureDetector(
                                      onTapDown: (_) => _btnAnimationController.forward(),
                                      onTapUp: (_) {
                                        _btnAnimationController.reverse();
                                        _submit(context);
                                      },
                                      onTapCancel: () => _btnAnimationController.reverse(),
                                      child: Transform.scale(
                                        scale: scale,
                                        child: Container(
                                          height: 58,
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [brandColor, brandAccent],
                                              begin: Alignment.centerLeft,
                                              end: Alignment.centerRight,
                                            ),
                                            borderRadius: BorderRadius.circular(18),
                                            boxShadow: [
                                              BoxShadow(
                                                color: brandColor.withValues(alpha: 0.25),
                                                blurRadius: 16,
                                                offset: const Offset(0, 6),
                                              ),
                                            ],
                                          ),
                                          alignment: Alignment.center,
                                          child: const Text(
                                            'Secure Sign In',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                              SizedBox(height: middleSpacing),

                              // Ecosystem Register Link Row
                              Center(
                                child: TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const RegisterScreen(),
                                      ),
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                  child: RichText(
                                    textAlign: TextAlign.center,
                                    text: TextSpan(
                                      style: const TextStyle(
                                        color: textSub,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      children: const [
                                        TextSpan(text: "Don't have an account? "),
                                        TextSpan(
                                          text: "Register Business",
                                          style: TextStyle(
                                            color: brandColor,
                                            fontWeight: FontWeight.bold,
                                            decoration: TextDecoration.underline,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool enabled = true,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onSubmitted,
  }) {
    return StatefulBuilder(
      builder: (context, setStateField) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: keyboardType,
            obscureText: isPassword ? !_passwordVisible : false,
            enabled: enabled,
            onSubmitted: onSubmitted,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
            cursorColor: brandColor,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: brandColor, size: 22),
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(
                        _passwordVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: Colors.grey[500],
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _passwordVisible = !_passwordVisible;
                        });
                        setStateField(() {});
                      },
                    )
                  : null,
              labelText: label,
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              floatingLabelStyle: const TextStyle(
                color: brandColor,
                fontWeight: FontWeight.bold,
              ),
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: brandColor, width: 1.8),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.12), width: 1.2),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        );
      },
    );
  }
}
