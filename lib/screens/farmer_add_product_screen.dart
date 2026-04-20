import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../config/app_environment.dart';
import '../models/farmer_listing.dart';
import '../theme/app_theme.dart';
import '../utils/image_source_utils.dart';

class FarmerAddProductScreen extends StatefulWidget {
  const FarmerAddProductScreen({super.key, this.initialListing});

  static const String routeName = '/farmer-add-product';

  final FarmerListing? initialListing;

  @override
  State<FarmerAddProductScreen> createState() => _FarmerAddProductScreenState();
}

class _FarmerAddProductScreenState extends State<FarmerAddProductScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _cropNameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;

  Uint8List? _selectedImageBytes;
  String? _existingImageUrl;
  bool _isPickingPhoto = false;
  bool _isSubmitting = false;

  bool get _isEditMode => widget.initialListing != null;

  @override
  void initState() {
    super.initState();
    _initSpeech();

    final FarmerListing? listing = widget.initialListing;
    if (listing == null) {
      return;
    }

    _cropNameController.text = listing.cropName;
    _quantityController.text = listing.quantityKg.toString();
    _priceController.text = listing.pricePerKg.toString();
    _descriptionController.text = listing.description;
    _locationController.text = listing.location;
    _existingImageUrl = listing.imageUrl;
  }

  void _initSpeech() async {
    try {
      await _speech.initialize();
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint("Speech recognition error: $e");
    }
  }

  void _startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      if (mounted) {
        setState(() => _isListening = true);
      }
      _speech.listen(
        onResult: (result) {
          if (mounted) {
            setState(() {
              _descriptionController.text = result.recognizedWords;
            });
          }
        },
      );
    }
  }

  void _stopListening() async {
    await _speech.stop();
    if (mounted) {
      setState(() => _isListening = false);
    }
  }

  @override
  void dispose() {
    _cropNameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _speech.cancel();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if ((value ?? '').trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  String? _numericPositive(String? value, String label) {
    if ((value ?? '').trim().isEmpty) {
      return '$label is required';
    }
    final double? parsed = double.tryParse(value!.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid $label';
    }
    return null;
  }

  Future<void> _pickPrimaryPhoto() async {
    if (_isSubmitting || _isPickingPhoto) {
      return;
    }

    setState(() => _isPickingPhoto = true);
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 86,
        maxWidth: 1800,
      );

      if (image == null || !mounted) {
        return;
      }

      final Uint8List bytes = await image.readAsBytes();
      if (!mounted) {
        return;
      }

      setState(() {
        _selectedImageBytes = bytes;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar('Unable to open gallery. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isPickingPhoto = false);
      }
    }
  }

  Future<String> _resolveImageUrl(FarmerListingCategory category) async {
    final Uint8List? selectedBytes = _selectedImageBytes;
    if (selectedBytes != null) {
      if (AppEnvironment.useFirebaseAuth) {
        return _uploadImage(selectedBytes);
      } else {
        return _uploadImage(selectedBytes); // Actually both will use the same method now
      }
    }

    final String existingUrl = (_existingImageUrl ?? '').trim();
    if (existingUrl.isNotEmpty) {
      return existingUrl;
    }

    return defaultImageForCategory(category);
  }

  Future<String> _uploadImage(Uint8List bytes) async {
    if (AppEnvironment.useFirebaseAuth) {
      // Use Firebase Storage when actual backend is configured
      final String uid = FirebaseAuth.instance.currentUser?.uid ?? 'unknown_user';
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}_listing.jpg';
      final Reference storageRef = FirebaseStorage.instance
          .ref()
          .child('listings/$uid/$fileName');

      final UploadTask uploadTask = storageRef.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    }

    final String cloudName =
        'dwliqvb4o'; // Replace with a valid Cloudinary cloud name if 'demo' fails.
    final String uploadPreset =
        'ryan1234'; // Replace with your public upload preset if needed.

    final Uri url = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final http.MultipartRequest request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: 'listing.jpg'),
      );

    final http.StreamedResponse response = await request.send();
    if (response.statusCode == 200) {
      final String responseData = await response.stream.bytesToString();
      final Map<String, dynamic> jsonResponse =
          jsonDecode(responseData) as Map<String, dynamic>;
      return jsonResponse['secure_url'] as String;
    } else {
      throw Exception('Failed to upload image to Cloudinary');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final FarmerListingCategory category = inferCategoryFromName(
        _cropNameController.text,
      );
      final int quantityKg = double.parse(
        _quantityController.text.trim(),
      ).round();
      final double pricePerKg = double.parse(_priceController.text.trim());
      final String imageUrl = await _resolveImageUrl(category);

      if (!mounted) {
        return;
      }

      final FarmerListing listing;
      if (_isEditMode) {
        final FarmerListing current = widget.initialListing!;
        listing = current.copyWith(
          cropName: _cropNameController.text.trim(),
          category: category,
          description: _descriptionController.text.trim(),
          location: _locationController.text.trim(),
          quantityKg: quantityKg,
          pricePerKg: pricePerKg,
          imageUrl: imageUrl,
        );
      } else {
        listing = FarmerListing(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          cropName: _cropNameController.text.trim(),
          category: category,
          description: _descriptionController.text.trim(),
          location: _locationController.text.trim(),
          quantityKg: quantityKg,
          pricePerKg: pricePerKg,
          imageUrl: imageUrl,
          isAvailable: true,
        );
      }

      if (!mounted) {
        return;
      }

      Navigator.pop(context, listing);
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar(
        'Unable to save listing right now. Please test Cloudinary upload settings or try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
        ),
        titleTextStyle: const TextStyle(
          color: AppColors.textDark,
          fontWeight: FontWeight.w700,
          fontSize: 20,
        ),
        title: Text(_isEditMode ? 'Edit Product' : 'Add Product'),
      ),
      body: Container(
        decoration: appBackground,
        child: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Photos',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textGrey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _PhotoPickerBox(
                          imageBytes: _selectedImageBytes,
                          imageSource: _existingImageUrl,
                          isBusy: _isSubmitting || _isPickingPhoto,
                          onTap: _pickPrimaryPhoto,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _selectedImageBytes == null
                              ? 'Tap to pick a product image from gallery.'
                              : AppEnvironment.useFirebaseAuth
                              ? 'Selected image will upload to Firebase Storage on submit.'
                              : 'Selected image will be embedded locally while mock mode is active.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textGrey,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text('Crop Name', style: AppTextStyles.label),
                        const SizedBox(height: 6),
                        _InputField(
                          controller: _cropNameController,
                          hint: 'e.g., Rice, Tomatoes, Carrots',
                          validator: (String? value) =>
                              _required(value, 'Crop Name'),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Text(
                                    'Quantity (kg)',
                                    style: AppTextStyles.label,
                                  ),
                                  const SizedBox(height: 6),
                                  _InputField(
                                    controller: _quantityController,
                                    hint: '0.00',
                                    keyboardType: TextInputType.number,
                                    validator: (String? value) =>
                                        _numericPositive(value, 'quantity'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Text(
                                    'Price (RS/kg)',
                                    style: AppTextStyles.label,
                                  ),
                                  const SizedBox(height: 6),
                                  _InputField(
                                    controller: _priceController,
                                    hint: '0.00',
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    validator: (String? value) =>
                                        _numericPositive(value, 'price'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Description',
                              style: AppTextStyles.label,
                            ),
                            IconButton(
                              onPressed: _isListening
                                  ? _stopListening
                                  : _startListening,
                              icon: Icon(
                                _isListening ? Icons.mic : Icons.mic_none,
                                color: _isListening
                                    ? AppColors.primary
                                    : AppColors.textGrey,
                              ),
                              tooltip: 'Use voice to dictate description',
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _InputField(
                          controller: _descriptionController,
                          hint:
                              'Describe your produce (quality, harvest date...)',
                          minLines: 3,
                          maxLines: 3,
                          validator: (String? value) =>
                              _required(value, 'Description'),
                        ),
                        const SizedBox(height: 10),
                        const Text('Location', style: AppTextStyles.label),
                        const SizedBox(height: 6),
                        _InputField(
                          controller: _locationController,
                          hint: 'Select your location',
                          suffixIcon: const Icon(
                            Icons.location_on_outlined,
                            color: AppColors.cardBorder,
                            size: 18,
                          ),
                          validator: (String? value) =>
                              _required(value, 'Location'),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.white,
                                ),
                              ),
                            )
                          : Text(
                              _isEditMode ? 'Save Changes' : 'Post Listing',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoPickerBox extends StatelessWidget {
  const _PhotoPickerBox({
    required this.onTap,
    required this.isBusy,
    this.imageBytes,
    this.imageSource,
  });

  final VoidCallback onTap;
  final bool isBusy;
  final Uint8List? imageBytes;
  final String? imageSource;

  @override
  Widget build(BuildContext context) {
    final String normalizedSource = (imageSource ?? '').trim();
    final Uint8List? bytes = imageBytes ?? decodeDataImageUri(normalizedSource);
    final bool hasNetworkImage = normalizedSource.isNotEmpty && bytes == null;

    return InkWell(
      onTap: isBusy ? null : onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 96,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: bytes != null
                  ? Image.memory(bytes, fit: BoxFit.cover)
                  : hasNetworkImage
                  ? Image.network(
                      normalizedSource,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return const _PhotoPickerPlaceholder();
                      },
                    )
                  : const _PhotoPickerPlaceholder(),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.58),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  bytes != null || hasNetworkImage ? 'Change' : 'Pick Photo',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (isBusy)
              const ColoredBox(
                color: Color.fromRGBO(255, 255, 255, 0.58),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PhotoPickerPlaceholder extends StatelessWidget {
  const _PhotoPickerPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.add_photo_alternate_outlined,
            color: AppColors.cardBorder,
            size: 24,
          ),
          SizedBox(height: 4),
          Text(
            'Add product image',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.minLines,
    this.maxLines = 1,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int? minLines;
  final int maxLines;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.cardBorder, fontSize: 14),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}
