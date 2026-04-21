import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../config/app_environment.dart';
import '../models/customer_cart.dart';
import '../theme/app_theme.dart';

class AIRecipeWidget extends StatefulWidget {
  const AIRecipeWidget({super.key, required this.cartItems});

  final List<CustomerCartItem> cartItems;

  @override
  State<AIRecipeWidget> createState() => _AIRecipeWidgetState();
}

class _AIRecipeWidgetState extends State<AIRecipeWidget> {
  bool _isLoading = false;
  String _recipeIdea = "";
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    // Only auto-load if items are present
    if (widget.cartItems.isNotEmpty) {
      _generateRecipe();
    }
  }

  @override
  void didUpdateWidget(AIRecipeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Regenerate if cart items changed significantly (just a basic check)
    if (oldWidget.cartItems.length != widget.cartItems.length) {
      if (widget.cartItems.isEmpty) {
        setState(() {
          _recipeIdea = "";
          _errorMessage = "";
        });
      } else {
        _generateRecipe();
      }
    }
  }

  Future<void> _generateRecipe() async {
    final String apiKey = AppEnvironment.geminiApiKey;
    if (apiKey.isEmpty) {
      setState(() {
        final parts = widget.cartItems.map((e) => e.name).join(', ');
        _recipeIdea =
            "With $parts, you could make a wonderful farm-fresh salad! (Add Gemini API key for AI recipes)";
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });

    try {
      final model = GenerativeModel(model: 'gemini-flash-latest', apiKey: apiKey);

      final ingredientNames = widget.cartItems.map((i) => i.name).join(', ');
      final prompt =
          'I have these ingredients in my grocery cart: $ingredientNames. Generate one very short "Complete the Meal" recipe idea (2-3 sentences max) that uses these items. Also suggest 1-2 missing ingredients I should add to my cart to make the recipe perfect.';

      final response = await model.generateContent([Content.text(prompt)]);

      if (mounted) {
        setState(() {
          _recipeIdea = response.text?.trim() ?? "Could not generate a recipe.";
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "AI Recipe Service unavailable.";
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cartItems.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1), // very light green
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text(
                'AI Recipe Idea',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'Chef AI is thinking of a recipe...',
                style: TextStyle(fontSize: 13, color: AppColors.primary.withValues(alpha: 0.8)),
              ),
            )
          else if (_errorMessage.isNotEmpty)
            Text(
              _errorMessage,
              style: const TextStyle(fontSize: 13, color: Color(0xFF991B1B)),
            )
          else
            Text(
              _recipeIdea,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textDark,
              ),
            ),
        ],
      ),
    );
  }
}
