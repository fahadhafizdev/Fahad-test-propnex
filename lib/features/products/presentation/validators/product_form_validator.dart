import '../../domain/entities/product.dart';

class ProductFormValidator {
  const ProductFormValidator._();

  static const int maxImageSizeBytes = 5 * 1024 * 1024;
  static const Set<String> allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  static String? validateImage({
    required ProductImageFile? selectedImage,
    required bool hasExistingImage,
    required bool isEditing,
  }) {
    if (selectedImage == null) {
      if (isEditing && hasExistingImage) return null;
      return 'Product photo is required.';
    }

    if (selectedImage.bytes.isEmpty) {
      return 'Selected image file is empty.';
    }

    if (selectedImage.sizeInBytes > maxImageSizeBytes) {
      return 'Image size must not exceed 5 MB.';
    }

    final ext = _extractExtension(selectedImage.filename);
    if (!allowedExtensions.contains(ext)) {
      return 'Only JPG, PNG, or WEBP images are supported.';
    }

    return null;
  }

  static String? validateTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Title is required.';
    if (text.length < 3) return 'Title must be at least 3 characters.';
    if (text.length > 100) return 'Title must be 100 characters or less.';
    return null;
  }

  static String? validateCategory(
    String? value,
    List<String> allowedCategories,
  ) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Category is required.';
    if (allowedCategories.isNotEmpty && !allowedCategories.contains(text)) {
      return 'Select a valid category from the list.';
    }
    return null;
  }

  static String? validatePrice(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Price is required.';
    final parsed = double.tryParse(text);
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid price greater than 0.';
    }
    return null;
  }

  static String? validateStock(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final parsed = int.tryParse(text);
    if (parsed == null || parsed < 0) {
      return 'Enter a valid stock of 0 or more.';
    }
    return null;
  }

  static String? validateDescription(String? value) {
    final text = value?.trim() ?? '';
    if (text.length > 500) {
      return 'Description must be 500 characters or less.';
    }
    return null;
  }

  static String _extractExtension(String filename) {
    final dotIndex = filename.lastIndexOf('.');
    if (dotIndex < 0 || dotIndex == filename.length - 1) return '';
    return filename.substring(dotIndex + 1).toLowerCase();
  }
}
