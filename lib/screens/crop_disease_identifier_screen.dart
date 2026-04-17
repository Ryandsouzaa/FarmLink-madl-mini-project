import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../config/app_environment.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class CropDiseaseIdentifierScreen extends StatefulWidget {
  const CropDiseaseIdentifierScreen({super.key});

  @override
  State<CropDiseaseIdentifierScreen> createState() => _CropDiseaseIdentifierScreenState();
}

class _CropDiseaseIdentifierScreenState extends State<CropDiseaseIdentifierScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  bool _isAnalyzing = false;
  String? _analysisResult;
  String? _errorMessage;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _analysisResult = null;
          _errorMessage = null;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to pick image: $e';
      });
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    final String apiKey = AppEnvironment.geminiApiKey;
    if (apiKey.isEmpty) {
      setState(() {
        _errorMessage = 'Gemini API Key is missing. Please set GEMINI_API_KEY environment variable.';
      });
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _analysisResult = null;
      _errorMessage = null;
    });

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash', // Pro or Flash, 1.5 allows vision capabilities implicitly
        apiKey: apiKey,
      );

      final prompt = TextPart(
          'You are an expert agronomist and plant pathologist. Look at this image of a plant/crop. Identify any visible diseases, pests, or deficiencies. Then provide a concise, practical treatment plan, suggesting both organic and chemical options if applicable.');
      final imageBytes = await _selectedImage!.readAsBytes();
      final imageParts = [
        DataPart('image/jpeg', imageBytes),
      ];

      final response = await model.generateContent([
        Content.multi([prompt, ...imageParts])
      ]);

      setState(() {
        _analysisResult = response.text;
        _isAnalyzing = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Analysis failed: $e';
        _isAnalyzing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGradientStart,
      appBar: AppBar(
        title: const Text('AI Disease Identifier', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: AppColors.backgroundGradientStart,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
      ),
      body: Container(
        decoration: appBackground,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Upload a photo of your crop to instantly identify diseases or pests and receive treatment plans.',
                        style: AppTextStyles.subheading,
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: GestureDetector(
                          onTap: () => _showImageSourceActionSheet(context),
                          child: Container(
                            width: double.infinity,
                            height: 250,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _selectedImage == null ? AppColors.primary : AppColors.inputBorder,
                                width: _selectedImage == null ? 2 : 1,
                                style: _selectedImage == null ? BorderStyle.solid : BorderStyle.solid,
                              ),
                            ),
                            clipBehavior: Clip.hardEdge,
                            child: _selectedImage != null
                                ? Image.file(
                                    _selectedImage!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  )
                                : const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_a_photo, size: 48, color: AppColors.primary),
                                      SizedBox(height: 12),
                                      Text(
                                        'Tap to take or choose a photo',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                      if (_selectedImage != null && !_isAnalyzing && _analysisResult == null) ...[
                        const SizedBox(height: 24),
                        PrimaryButton(
                          onPressed: _analyzeImage,
                          label: 'Identify Disease',
                        ),
                      ],
                      if (_isAnalyzing) ...[
                        const SizedBox(height: 48),
                        const Center(
                          child: Column(
                            children: [
                              CircularProgressIndicator(color: AppColors.primary),
                              SizedBox(height: 16),
                              Text('Analyzing image with AI...', style: TextStyle(color: AppColors.textGrey, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFECACA)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: Color(0xFFEF4444)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (_analysisResult != null) ...[
                        const SizedBox(height: 24),
                        const Text(
                          'Analysis Result',
                          style: AppTextStyles.label,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.primaryLight, width: 2),
                          ),
                          child: Text(
                            _analysisResult!,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showImageSourceActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppColors.primary),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: AppColors.primary),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
