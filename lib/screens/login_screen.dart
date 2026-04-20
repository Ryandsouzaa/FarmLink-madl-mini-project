import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../state/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'reset_password_screen.dart';

enum _LoginMode { password, otp }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const String routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  _LoginMode _loginMode = _LoginMode.password;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  bool _otpRequested = false;
  OtpInputType _otpInputType = OtpInputType.code;
  String? _otpHintMessage;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  String? _validateIdentifier(String? value) {
    final String input = (value ?? '').trim();
    if (input.isEmpty) {
      return 'Please enter email or phone';
    }

    if (input.contains('@')) {
      final RegExp emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
      if (!emailRegex.hasMatch(input)) {
        return 'Please enter a valid email';
      }
      return null;
    }

    final String digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8) {
      return 'Please enter a valid phone';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final String input = (value ?? '').trim();
    if (input.isEmpty) {
      return 'Please enter your password';
    }
    if (input.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  Future<void> _handlePasswordLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);
    final AuthController auth = context.read<AuthController>();
    final bool success = await auth.login(
      identifier: _identifierController.text,
      password: _passwordController.text,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      _navigateToHome(auth);
    } else {
      _showSnack(auth.errorMessage ?? 'Login failed');
    }

    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleRequestOtp() async {
    final String? identifierError = _validateIdentifier(
      _identifierController.text,
    );
    if (identifierError != null) {
      _showSnack(identifierError);
      return;
    }

    setState(() => _isSubmitting = true);
    final AuthController auth = context.read<AuthController>();
    final OtpRequestResult? result = await auth.requestOtp(
      identifier: _identifierController.text,
    );

    if (!mounted) {
      return;
    }

    if (result == null) {
      _showSnack(auth.errorMessage ?? 'Unable to send OTP');
      setState(() => _isSubmitting = false);
      return;
    }

    setState(() {
      _otpRequested = true;
      _otpInputType = result.inputType;
      _otpHintMessage = result.message;
      _isSubmitting = false;
    });

    _showSnack(result.message);

    if (result.inputType == OtpInputType.none && auth.isLoggedIn) {
      _navigateToHome(auth);
    }
  }

  Future<void> _handleOtpLogin() async {
    final String? identifierError = _validateIdentifier(
      _identifierController.text,
    );
    if (identifierError != null) {
      _showSnack(identifierError);
      return;
    }

    final String? otpError = _validateOtpValue(_otpController.text);
    if (otpError != null) {
      _showSnack(otpError);
      return;
    }

    setState(() => _isSubmitting = true);
    final AuthController auth = context.read<AuthController>();
    final bool success = await auth.loginWithOtp(
      identifier: _identifierController.text,
      otpValue: _otpController.text,
    );

    if (!mounted) {
      return;
    }

    setState(() => _isSubmitting = false);

    if (success) {
      _navigateToHome(auth);
    } else {
      _showSnack(auth.errorMessage ?? 'OTP login failed');
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isSubmitting = true);
    final AuthController auth = context.read<AuthController>();
    final bool success = await auth.signInWithGoogle();

    if (!mounted) {
      return;
    }

    setState(() => _isSubmitting = false);

    if (success) {
      _navigateToHome(auth);
    } else {
      _showSnack(auth.errorMessage ?? 'Google sign in failed');
    }
  }

  Future<void> _handleAppleSignIn() async {
    setState(() => _isSubmitting = true);
    final AuthController auth = context.read<AuthController>();
    final bool success = await auth.signInWithApple();

    if (!mounted) {
      return;
    }

    setState(() => _isSubmitting = false);

    if (success) {
      _navigateToHome(auth);
    } else {
      _showSnack(auth.errorMessage ?? 'Apple sign in failed');
    }
  }

  String? _validateOtpValue(String? value) {
    final String input = (value ?? '').trim();
    if (input.isEmpty) {
      return _otpInputType == OtpInputType.emailLink
          ? 'Paste the sign-in link from email'
          : 'Please enter the OTP';
    }

    if (_otpInputType == OtpInputType.code &&
        !RegExp(r'^\d{6}$').hasMatch(input)) {
      return 'OTP must be a 6-digit code';
    }

    return null;
  }

  void _navigateToHome(AuthController auth) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      auth.currentHomeRoute,
      (Route<dynamic> route) => false,
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _switchMode(_LoginMode mode) {
    if (_loginMode == mode) {
      return;
    }

    setState(() {
      _loginMode = mode;
      _otpRequested = false;
      _otpHintMessage = null;
      _otpController.clear();
    });
  }

  Widget _buildModeChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.inputBorder,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.white : AppColors.textDark,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: appBackground,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const SizedBox(height: 34),
                      const Center(child: FarmLinkLogo(size: 62)),
                      const SizedBox(height: 34),
                      const Text(
                        'Welcome Back!',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Login to your account',
                        style: AppTextStyles.subheading,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: <Widget>[
                          _buildModeChip(
                            label: 'Password',
                            selected: _loginMode == _LoginMode.password,
                            onTap: () => _switchMode(_LoginMode.password),
                          ),
                          const SizedBox(width: 8),
                          _buildModeChip(
                            label: 'OTP',
                            selected: _loginMode == _LoginMode.otp,
                            onTap: () => _switchMode(_LoginMode.otp),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      const Text('Email or Phone', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      AppTextField(
                        hint: 'Enter email or phone',
                        controller: _identifierController,
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateIdentifier,
                        textInputAction: _loginMode == _LoginMode.password
                            ? TextInputAction.next
                            : TextInputAction.done,
                      ),
                      if (_loginMode == _LoginMode.password) ...<Widget>[
                        const SizedBox(height: 16),
                        const Text('Password', style: AppTextStyles.label),
                        const SizedBox(height: 8),
                        AppTextField(
                          hint: 'Enter password',
                          obscure: _obscurePassword,
                          controller: _passwordController,
                          validator: _validatePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.cardBorder,
                            ),
                            onPressed: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                ResetPasswordScreen.routeName,
                              );
                            },
                            child: const Text(
                              'Forgot Password?',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (_loginMode == _LoginMode.otp) ...<Widget>[
                        const SizedBox(height: 12),
                        Text(
                          'Request OTP to login with phone code or email sign-in link.',
                          style: AppTextStyles.subheading.copyWith(
                            fontSize: 13,
                          ),
                        ),
                        if (_otpRequested &&
                            _otpInputType != OtpInputType.none) ...<Widget>[
                          const SizedBox(height: 14),
                          Text(
                            _otpInputType == OtpInputType.emailLink
                                ? 'Email Sign-In Link'
                                : 'OTP Code',
                            style: AppTextStyles.label,
                          ),
                          const SizedBox(height: 8),
                          AppTextField(
                            hint: _otpInputType == OtpInputType.emailLink
                                ? 'Paste sign-in link from email'
                                : 'Enter 6-digit OTP',
                            controller: _otpController,
                            keyboardType: _otpInputType == OtpInputType.code
                                ? TextInputType.number
                                : TextInputType.url,
                            validator: _validateOtpValue,
                          ),
                        ],
                        if (_otpHintMessage != null) ...<Widget>[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _otpHintMessage!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                      const SizedBox(height: 24),
                      if (_loginMode == _LoginMode.password)
                        PrimaryButton(
                          text: 'Login with Password',
                          onPressed: _handlePasswordLogin,
                          isLoading: _isSubmitting,
                        ),
                      if (_loginMode == _LoginMode.otp)
                        PrimaryButton(
                          text: _otpRequested ? 'Resend OTP' : 'Send OTP',
                          onPressed: _handleRequestOtp,
                          isLoading: _isSubmitting,
                        ),
                      if (_loginMode == _LoginMode.otp &&
                          _otpRequested &&
                          _otpInputType != OtpInputType.none) ...<Widget>[
                        const SizedBox(height: 10),
                        PrimaryButton(
                          text: 'Verify OTP and Login',
                          onPressed: _handleOtpLogin,
                          outlined: true,
                          isLoading: _isSubmitting,
                        ),
                      ],
                      const SizedBox(height: 24),
                      Row(
                        children: <Widget>[
                          const Expanded(
                            child: Divider(color: AppColors.inputBorder),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'Or continue with',
                              style: TextStyle(
                                color: AppColors.cardBorder,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const Expanded(
                            child: Divider(color: AppColors.inputBorder),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _SocialButton(
                              label: 'Google',
                              leading: const Text(
                                'G',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 21,
                                  color: Colors.black,
                                ),
                              ),
                              onTap: _isSubmitting
                                  ? () {}
                                  : () => _handleGoogleSignIn(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SocialButton(
                              label: 'Apple',
                              leading: const Icon(
                                Icons.apple,
                                color: Colors.black,
                                size: 18,
                              ),
                              onTap: _isSubmitting
                                  ? () {}
                                  : () => _handleAppleSignIn(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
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
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.leading,
    required this.onTap,
  });

  final String label;
  final Widget leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            leading,
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
