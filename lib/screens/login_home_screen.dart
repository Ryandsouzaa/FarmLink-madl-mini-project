import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class LoginHomeScreen extends StatelessWidget {
  const LoginHomeScreen({super.key});

  static const String routeName = '/login-home';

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      height: 188,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: Stack(
                        children: <Widget>[
                          Positioned(
                            top: 16,
                            left: 18,
                            child: Container(
                              height: 16,
                              width: 16,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFACC15),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          const Center(
                            child: Icon(
                              Icons.agriculture,
                              size: 86,
                              color: AppColors.primaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Fresh from Farm to\nYour Door',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const _FeatureRow(
                      icon: Icons.local_shipping,
                      text: 'Direct delivery from local farmers',
                    ),
                    const SizedBox(height: 10),
                    const _FeatureRow(
                      icon: Icons.eco,
                      text: '100% organic produce',
                    ),
                    const SizedBox(height: 10),
                    const _FeatureRow(
                      icon: Icons.savings,
                      text: 'Fair prices for everyone',
                    ),
                    const SizedBox(height: 26),
                    PrimaryButton(
                      text: 'Register Now',
                      onPressed: () {
                        Navigator.pushNamed(context, RegisterScreen.routeName);
                      },
                    ),
                    const SizedBox(height: 10),
                    PrimaryButton(
                      text: 'Login',
                      outlined: true,
                      onPressed: () {
                        Navigator.pushNamed(context, LoginScreen.routeName);
                      },
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: GestureDetector(
                        onTap: () async {
                          final AuthController auth = context
                              .read<AuthController>();
                          final bool success = await auth.continueAsGuest();
                          if (!context.mounted) {
                            return;
                          }

                          if (success) {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              auth.currentHomeRoute,
                              (Route<dynamic> route) => false,
                            );
                            return;
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                auth.errorMessage ??
                                    'Unable to continue as guest',
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          'Guest Login',
                          style: AppTextStyles.link,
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
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, color: AppColors.primary, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textDark,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
