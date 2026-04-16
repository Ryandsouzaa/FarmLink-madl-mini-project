import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FarmLinkLogo extends StatelessWidget {
  const FarmLinkLogo({super.key, this.size = 60});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: size * 1.2,
          height: size * 0.8,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Positioned(
                left: size * 0.05,
                child: Transform.rotate(
                  angle: -0.55,
                  child: Icon(
                    Icons.spa_rounded,
                    color: AppColors.primaryLight,
                    size: size * 0.7,
                  ),
                ),
              ),
              Positioned(
                right: size * 0.05,
                child: Transform.rotate(
                  angle: 0.55,
                  child: Icon(
                    Icons.spa_rounded,
                    color: AppColors.primaryLight,
                    size: size * 0.7,
                  ),
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              'Farm',
              style: TextStyle(
                fontSize: size * 0.58,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: size * 0.06, left: size * 0.02),
              child: Text(
                'LINK',
                style: TextStyle(
                  fontSize: size * 0.16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.outlined = false,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool outlined;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final Widget child = isLoading
        ? SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                outlined ? AppColors.primary : AppColors.white,
              ),
            ),
          )
        : Text(
            text,
            style: TextStyle(
              color: outlined ? AppColors.primary : AppColors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          );

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: outlined
          ? OutlinedButton(
              onPressed: isLoading ? null : onPressed,
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: child,
            )
          : ElevatedButton(
              onPressed: isLoading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: child,
            ),
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.hint,
    this.obscure = false,
    this.controller,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
    this.textInputAction,
    this.onChanged,
  });

  final String hint;
  final bool obscure;
  final TextEditingController? controller;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      textInputAction: textInputAction,
      onChanged: onChanged,
      style: const TextStyle(
        color: AppColors.textDark,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.cardBorder, fontSize: 16),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
    );
  }
}
