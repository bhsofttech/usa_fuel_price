import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import 'storage_service.dart';

class ImagePickerService {
  static final ImagePickerService instance = ImagePickerService._init();
  final ImagePicker _picker = ImagePicker();

  ImagePickerService._init();

  Future<String?> pickImage({
    required ImageSource source,
    String prefix = 'img',
  }) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );

      if (pickedFile == null) return null;

      // Save locally to persistent app directory
      final localPath = await StorageService.instance.saveImageLocally(
        pickedFile.path,
        prefix: prefix,
      );
      return localPath;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  Future<String?> showImageSourceDialog(BuildContext context, {String prefix = 'img'}) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.adaptiveSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.adaptiveBorderSubtle(ctx),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Select Image Source',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.adaptiveTextPrimary(ctx),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.camera_alt_outlined, color: AppColors.adaptivePrimaryIcon(ctx)),
                title: Text('Take Photo', style: TextStyle(color: AppColors.adaptiveTextPrimary(ctx), fontWeight: FontWeight.w500)),
                subtitle: Text('Use device camera', style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx))),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: Icon(Icons.photo_library_outlined, color: AppColors.adaptivePrimaryIcon(ctx)),
                title: Text('Choose from Gallery', style: TextStyle(color: AppColors.adaptiveTextPrimary(ctx), fontWeight: FontWeight.w500)),
                subtitle: Text('Pick an existing photo', style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx))),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source != null) {
      return await pickImage(source: source, prefix: prefix);
    }
    return null;
  }

  Future<String?> pickAndSaveImage(BuildContext context, {String prefix = 'img'}) async {
    return await showImageSourceDialog(context, prefix: prefix);
  }
}
