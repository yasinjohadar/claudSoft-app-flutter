import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_strings.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/core/utils/app_validator.dart';
import 'package:claudsoft_app/core/utils/app_helper.dart';
import 'package:claudsoft_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:claudsoft_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:claudsoft_app/shared/screens/main_navigation_screen.dart';
import 'package:claudsoft_app/shared/widgets/widgets.dart';

/// Login screen with email and password authentication
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (!_formKey.currentState!.validate()) return;

    context.read<AuthCubit>().login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final glass = GlassTheme.of(context);

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
          );
        } else if (state is AuthError) {
          AppHelper.showErrorSnackBar(context, state.message);
        }
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: glass.scaffoldGradient,
              stops: glass.scaffoldGradientStops,
            ),
          ),
          child: Stack(
            children: [
              // Animated / Blurred Background Orbs for Glassmorphism depth
              Positioned(
                top: -screenSize.height * 0.1,
                right: -screenSize.width * 0.1,
                child: Container(
                  width: screenSize.width * 0.7,
                  height: screenSize.width * 0.7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: glass.orbBlue,
                  ),
                ),
              ),
              Positioned(
                bottom: screenSize.height * 0.1,
                left: -screenSize.width * 0.2,
                child: Container(
                  width: screenSize.width * 0.75,
                  height: screenSize.width * 0.75,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: glass.orbOrange,
                  ),
                ),
              ),
              Positioned.fill(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 50.0, sigmaY: 50.0),
                  child: Container(
                    color: glass.backdropOverlay,
                  ),
                ),
              ),
              
              // Main Content
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // App Logo
                          Center(
                            child: Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                color: glass.iconCircleBackground,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: glass.borderColor,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: glass.shadowColor,
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Image(
                                  image: AssetImage('assets/logo/logo.png'),
                                  width: 60,
                                  height: 60,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                          
                          // Glassmorphic Card
                          ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: BackdropFilter(
                              filter: ui.ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                                decoration: BoxDecoration(
                                  color: glass.cardColor,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: glass.borderColor,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: glass.shadowColor,
                                      blurRadius: 30,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Welcome text
                                    Text(
                                      AppStrings.welcomeBack,
                                      style: AppTextStyles.heading1.copyWith(
                                        color: AppColors.primaryBlueDark,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      AppStrings.loginSubtitle,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                    const SizedBox(height: 32),
                                    
                                    // Email field
                                    CustomTextFormField(
                                      controller: _emailController,
                                      label: AppStrings.email,
                                      hint: AppStrings.emailHint,
                                      keyboardType: TextInputType.emailAddress,
                                      prefixIcon: Icon(Icons.email_outlined, color: AppColors.primaryBlueLight.withValues(alpha: 0.7)),
                                      validator: AppValidator.validateEmail,
                                      textInputAction: TextInputAction.next,
                                    ),
                                    const SizedBox(height: 20),
                                    
                                    // Password field
                                    CustomTextFormField(
                                      controller: _passwordController,
                                      label: AppStrings.password,
                                      hint: AppStrings.passwordHint,
                                      obscureText: _obscurePassword,
                                      prefixIcon: Icon(Icons.lock_outline, color: AppColors.primaryBlueLight.withValues(alpha: 0.7)),
                                      suffixIcon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        color: AppColors.primaryBlueLight.withValues(alpha: 0.7),
                                      ),
                                      onSuffixIconTap: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                      validator: AppValidator.validatePassword,
                                      textInputAction: TextInputAction.done,
                                    ),
                                    const SizedBox(height: 12),
                                    
                                    // Forgot password
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: TextButton(
                                        onPressed: () {},
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          minimumSize: Size.zero,
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: Text(
                                          AppStrings.forgotPassword,
                                          style: AppTextStyles.bodyMedium.copyWith(
                                            color: AppColors.accentOrangeDark,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 32),
                                    
                                    // Login button
                                    BlocBuilder<AuthCubit, AuthState>(
                                      builder: (context, state) {
                                        return AnimatedLoginButton(
                                          isLoading: state is AuthLoading,
                                          onPressed: _onLogin,
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnimatedLoginButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const AnimatedLoginButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  State<AnimatedLoginButton> createState() => _AnimatedLoginButtonState();
}

class _AnimatedLoginButtonState extends State<AnimatedLoginButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) {
          _controller.reverse();
          widget.onPressed();
        },
        onTapCancel: () => _controller.reverse(),
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isHovered 
                    ? [AppColors.primaryBlueLight, AppColors.secondaryBlue]
                    : [AppColors.primaryBlue, AppColors.secondaryBlue],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(alpha: _isHovered ? 0.6 : 0.3),
                  blurRadius: _isHovered ? 20 : 10,
                  offset: Offset(0, _isHovered ? 8 : 4),
                ),
              ],
            ),
            child: Center(
              child: widget.isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      AppStrings.login,
                      style: AppTextStyles.buttonLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

