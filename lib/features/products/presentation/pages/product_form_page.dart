import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/app_permission_service.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/product_image.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';
import '../validators/product_form_validator.dart';

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.product});

  final Product? product;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _descriptionController;

  String? _selectedCategory;
  ProductImageFile? _selectedImage;
  String? _imageError;
  bool _hasAttemptedSubmit = false;
  bool _pickingImage = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _titleController = TextEditingController(text: product?.title ?? '');
    _priceController = TextEditingController(
      text: product != null ? product.price.toString() : '',
    );
    _selectedCategory = product != null && product.category.trim().isNotEmpty
        ? product.category.trim()
        : null;
    _stockController = TextEditingController(
      text: product != null ? product.stock.toString() : '',
    );
    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductProvider>().loadCategories();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<ProductImageFile?> _pickImage(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1400,
      imageQuality: 85,
    );
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    final name = picked.name.trim().isEmpty ? 'product.jpg' : picked.name;
    return ProductImageFile(bytes: bytes, filename: name);
  }

  Future<void> _chooseImageSource() async {
    if (_pickingImage) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(8.w, 12.h, 8.w, 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36.w,
                  height: 4.h,
                  margin: EdgeInsets.only(bottom: 10.h),
                  decoration: BoxDecoration(
                    color: AppColor.border,
                    borderRadius: BorderRadius.circular(AppDimen.radiusPill),
                  ),
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColor.primaryContainer,
                    foregroundColor: AppColor.onPrimaryContainer,
                    child: Icon(Icons.photo_library_outlined),
                  ),
                  title: const Text('Photo Library'),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.gallery),
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColor.primaryContainer,
                    foregroundColor: AppColor.onPrimaryContainer,
                    child: Icon(Icons.photo_camera_outlined),
                  ),
                  title: const Text('Camera'),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.camera),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null || !mounted) return;

    final permissionService = context.read<AppPermissionService>();
    final messenger = ScaffoldMessenger.of(context);

    // Minta izin kamera lebih dulu sebelum membuka kamera pada real device.
    if (source == ImageSource.camera) {
      final permissionResult = await permissionService
          .requestCameraPermission();
      if (!mounted) return;
      if (permissionResult == AppPermissionResult.denied) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Izin kamera diperlukan untuk mengambil foto produk.',
            ),
          ),
        );
        return;
      }
      if (permissionResult == AppPermissionResult.permanentlyDenied) {
        await _showPermissionSettingsDialog(source);
        return;
      }
    }

    setState(() => _pickingImage = true);
    try {
      final file = await _pickImage(source);
      if (!mounted || file == null) return;

      final error = ProductFormValidator.validateImage(
        selectedImage: file,
        hasExistingImage: widget.product?.hasAnyImage ?? false,
        isEditing: _isEditing,
      );
      setState(() {
        _selectedImage = file;
        _imageError = error;
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      if (_isPermissionDeniedCode(e.code)) {
        await _showPermissionSettingsDialog(source);
      } else {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Gagal mengakses gambar. Silakan coba lagi.'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Unable to select image. Please retry.')),
      );
    } finally {
      if (mounted) {
        setState(() => _pickingImage = false);
      }
    }
  }

  bool _isPermissionDeniedCode(String code) {
    return code == 'camera_access_denied' ||
        code == 'camera_access_restricted' ||
        code == 'photo_access_denied' ||
        code == 'photo_access_restricted';
  }

  Future<void> _showPermissionSettingsDialog(ImageSource source) async {
    final permissionService = context.read<AppPermissionService>();
    final isCamera = source == ImageSource.camera;
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isCamera ? 'Izin Kamera Diperlukan' : 'Izin Galeri Diperlukan',
          ),
          content: Text(
            isCamera
                ? 'Akses kamera diblokir. Aktifkan izin kamera melalui pengaturan aplikasi untuk mengambil foto produk.'
                : 'Akses galeri foto diblokir. Aktifkan izin galeri melalui pengaturan aplikasi untuk memilih foto produk.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Buka Pengaturan'),
            ),
          ],
        );
      },
    );

    if (openSettings == true) {
      await permissionService.openSystemSettings();
    }
  }

  void _clearSelectedImage() {
    setState(() {
      _selectedImage = null;
      _imageError = _hasAttemptedSubmit
          ? ProductFormValidator.validateImage(
              selectedImage: null,
              hasExistingImage: widget.product?.hasAnyImage ?? false,
              isEditing: _isEditing,
            )
          : null;
    });
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    final imageError = ProductFormValidator.validateImage(
      selectedImage: _selectedImage,
      hasExistingImage: widget.product?.hasAnyImage ?? false,
      isEditing: _isEditing,
    );

    setState(() {
      _hasAttemptedSubmit = true;
      _imageError = imageError;
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || imageError != null) return;

    final provider = context.read<ProductProvider>();
    if (provider.isSubmitting) return;

    final title = _titleController.text.trim();
    final price = double.parse(_priceController.text.trim());
    final category = _selectedCategory!;
    final rawStock = _stockController.text.trim();
    final stock = rawStock.isEmpty ? 0 : int.parse(rawStock);
    final description = _descriptionController.text.trim();

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final Product saved;
      if (_isEditing) {
        saved = await provider.updateProduct(
          widget.product!,
          title: title,
          price: price,
          category: category,
          description: description,
          stock: stock,
          image: _selectedImage,
        );
      } else {
        saved = await provider.addProduct(
          title: title,
          price: price,
          category: category,
          description: description,
          stock: stock,
          image: _selectedImage,
        );
      }

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Product updated' : 'Product added'),
        ),
      );
      navigator.pop(saved);
    } on AppException catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Failed to save product. Please retry.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final isSubmitting = provider.isSubmitting;

    final rawCategories = provider.categories;
    final options = <String>[
      ...rawCategories,
      if (_selectedCategory != null &&
          _selectedCategory!.isNotEmpty &&
          !rawCategories.contains(_selectedCategory))
        _selectedCategory!,
    ];
    final currentCategory = options.contains(_selectedCategory)
        ? _selectedCategory
        : null;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(title: Text(_isEditing ? 'Edit Product' : 'Add Product')),
      body: Stack(
        children: [
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppDimen.maxContentWidth,
                  ),
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    // Sisakan ruang bawah agar input terakhir tetap terlihat di atas tombol sticky.
                    padding: EdgeInsets.fromLTRB(
                      16.w,
                      16.h,
                      16.w,
                      AppDimen.primaryCtaHeight + 56.h,
                    ),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: _hasAttemptedSubmit
                          ? AutovalidateMode.onUserInteraction
                          : AutovalidateMode.disabled,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _PhotoPickerSection(
                            selectedImage: _selectedImage,
                            existingProduct: widget.product,
                            errorText: _imageError,
                            disabled: isSubmitting || _pickingImage,
                            isEditing: _isEditing,
                            onPickTap: _chooseImageSource,
                            onClearTap: _selectedImage != null
                                ? _clearSelectedImage
                                : null,
                          ),
                          16.0.height,
                          Card(
                            child: Padding(
                              padding: AppDimen.cardPadding,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const _SectionHeader(
                                    title: 'Basic Information',
                                  ),
                                  14.0.height,
                                  TextFormField(
                                    controller: _titleController,
                                    enabled: !isSubmitting,
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      labelText: 'Title *',
                                      hintText: 'Enter product title',
                                    ),
                                    validator:
                                        ProductFormValidator.validateTitle,
                                  ),
                                  16.0.height,
                                  DropdownButtonFormField<String>(
                                    initialValue: currentCategory,
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      labelText: 'Category *',
                                      hintText: provider.isLoadingCategories
                                          ? 'Loading categories...'
                                          : 'Select a category',
                                    ),
                                    items: options
                                        .map(
                                          (slug) => DropdownMenuItem<String>(
                                            value: slug,
                                            child: Text(
                                              _formatCategoryLabel(slug),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: isSubmitting
                                        ? null
                                        : (value) {
                                            setState(
                                              () => _selectedCategory = value,
                                            );
                                          },
                                    validator: (value) =>
                                        ProductFormValidator.validateCategory(
                                          value,
                                          options,
                                        ),
                                  ),
                                  if (provider.categoriesError != null) ...[
                                    6.0.height,
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Could not refresh category list.',
                                            style: AppFont.bodySmall,
                                          ),
                                        ),
                                        TextButton(
                                          onPressed:
                                              provider.isLoadingCategories
                                              ? null
                                              : () => provider.loadCategories(
                                                  force: true,
                                                ),
                                          child: const Text('Retry'),
                                        ),
                                      ],
                                    ),
                                  ],
                                  16.0.height,
                                  TextFormField(
                                    controller: _descriptionController,
                                    enabled: !isSubmitting,
                                    maxLines: 4,
                                    maxLength: 500,
                                    textInputAction: TextInputAction.newline,
                                    decoration: const InputDecoration(
                                      labelText: 'Description',
                                      hintText: 'Optional product description',
                                      alignLabelWithHint: true,
                                    ),
                                    validator: ProductFormValidator
                                        .validateDescription,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          16.0.height,
                          Card(
                            child: Padding(
                              padding: AppDimen.cardPadding,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const _SectionHeader(
                                    title: 'Pricing & Inventory',
                                  ),
                                  14.0.height,
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      final numericStyle = AppFont.bodyMedium
                                          .copyWith(
                                            color: AppColor.ink,
                                            fontFeatures:
                                                AppFont.tabularFigures,
                                          );
                                      final priceField = TextFormField(
                                        controller: _priceController,
                                        enabled: !isSubmitting,
                                        style: numericStyle,
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        textInputAction: TextInputAction.next,
                                        decoration: const InputDecoration(
                                          labelText: 'Price *',
                                          hintText: '29.99',
                                          prefixText: '\$ ',
                                        ),
                                        validator:
                                            ProductFormValidator.validatePrice,
                                      );
                                      final stockField = TextFormField(
                                        controller: _stockController,
                                        enabled: !isSubmitting,
                                        style: numericStyle,
                                        keyboardType: TextInputType.number,
                                        textInputAction: TextInputAction.done,
                                        decoration: const InputDecoration(
                                          labelText: 'Stock',
                                          hintText: '0',
                                        ),
                                        validator:
                                            ProductFormValidator.validateStock,
                                      );

                                      if (constraints.maxWidth >= 420) {
                                        return Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(child: priceField),
                                            12.0.width,
                                            Expanded(child: stockField),
                                          ],
                                        );
                                      }

                                      return Column(
                                        children: [
                                          priceField,
                                          16.0.height,
                                          stockField,
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildStickySubmitBar(isSubmitting),
          ),
        ],
      ),
    );
  }

  Widget _buildStickySubmitBar(bool isSubmitting) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.card,
        border: const Border(top: BorderSide(color: AppColor.border)),
        boxShadow: [
          BoxShadow(
            color: AppColor.ink.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.center,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimen.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: SizedBox(
                width: double.infinity,
                height: AppDimen.primaryCtaHeight,
                child: FilledButton(
                  onPressed: isSubmitting ? null : _submit,
                  child: isSubmitting
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 18.r,
                              height: 18.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColor.onPrimary,
                              ),
                            ),
                            10.0.width,
                            const Text('Saving...'),
                          ],
                        )
                      : Text(_isEditing ? 'Save Changes' : 'Create Product'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatCategoryLabel(String slug) {
    if (slug.isEmpty) return 'General';
    return slug
        .split('-')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: AppFont.sectionHeader);
  }
}

class _PhotoPickerSection extends StatelessWidget {
  const _PhotoPickerSection({
    required this.selectedImage,
    required this.existingProduct,
    required this.errorText,
    required this.disabled,
    required this.isEditing,
    required this.onPickTap,
    required this.onClearTap,
  });

  final ProductImageFile? selectedImage;
  final Product? existingProduct;
  final String? errorText;
  final bool disabled;
  final bool isEditing;
  final VoidCallback onPickTap;
  final VoidCallback? onClearTap;

  @override
  Widget build(BuildContext context) {
    final hasExisting = existingProduct?.hasAnyImage ?? false;
    final hasAny = selectedImage != null || hasExisting;

    return Card(
      child: Padding(
        padding: AppDimen.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SectionHeader(title: 'Product Photo'),
            12.0.height,
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: errorText != null ? AppColor.error : AppColor.border,
                  width: errorText != null ? 1.5 : 1,
                ),
                borderRadius: BorderRadius.circular(AppDimen.radiusMd),
              ),
              child: ProductImage(
                localBytes:
                    selectedImage?.bytes ?? existingProduct?.localImageBytes,
                imageUrl: selectedImage != null
                    ? ''
                    : (existingProduct?.thumbnail ?? ''),
                semanticLabel:
                    existingProduct?.title ?? 'Product photo preview',
                width: double.infinity,
                height: AppDimen.formPreviewHeight,
                borderRadius: AppDimen.radiusMd - 1,
                fallbackIconSize: 36.r,
                emptyPlaceholder: _placeholder(),
              ),
            ),
            12.0.height,
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: disabled ? null : onPickTap,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(hasAny ? 'Change Photo' : 'Choose Photo'),
                  ),
                ),
                if (onClearTap != null) ...[
                  10.0.width,
                  TextButton.icon(
                    onPressed: disabled ? null : onClearTap,
                    style: TextButton.styleFrom(
                      minimumSize: Size(88.w, AppDimen.buttonHeight),
                    ),
                    icon: const Icon(Icons.close_rounded),
                    label: Text(isEditing ? 'Revert' : 'Remove'),
                  ),
                ],
              ],
            ),
            if (errorText != null) ...[
              8.0.height,
              Text(
                errorText!,
                style: AppFont.bodySmall.copyWith(color: AppColor.error),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return GestureDetector(
      onTap: onPickTap,
      behavior: HitTestBehavior.translucent,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52.r,
              height: 52.r,
              decoration: BoxDecoration(
                color: AppColor.card,
                shape: BoxShape.circle,
                border: Border.all(color: AppColor.border),
              ),
              child: Icon(
                Icons.image_outlined,
                size: 26.r,
                color: AppColor.inkMuted,
              ),
            ),
            10.0.height,
            Text(
              'JPG, PNG, or WEBP up to 5 MB',
              style: AppFont.bodySmall.copyWith(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
