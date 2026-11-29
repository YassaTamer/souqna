import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gap/flutter_gap.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:souqna/core/constants/app_categories.dart';
import 'package:souqna/core/constants/app_colors.dart';
import 'package:souqna/core/widgets/app_back_app_bar.dart';
import 'package:souqna/core/widgets/app_button.dart';
import 'package:souqna/core/widgets/app_dropdown_field.dart';
import 'package:souqna/core/widgets/app_text_field.dart';
import 'package:souqna/features/products/cubit/product_form_cubit.dart';
import 'package:souqna/features/products/cubit/product_form_state.dart';
import 'package:souqna/features/products/data/models/product_model.dart';
import 'package:souqna/features/products/presentation/widgets/photo_picker_section.dart';

class AddEditProductScreen extends StatefulWidget {
  const AddEditProductScreen({super.key, this.product});
  final ProductModel? product;
  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  bool get isEditMode => widget.product != null;
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _picker = ImagePicker();
  bool _showPhotoError = false;

  Future<void> _pickPhotos() async {
    final cubit = context.read<ProductFormCubit>();
    final remaining = ProductFormCubit.maxPhotos - cubit.state.photos.length;
    if (remaining <= 0) return;
    List<XFile> pickedImages;
    if (remaining == 1) {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 80,
      );
      pickedImages = image == null ? [] : [image];
    } else {
      pickedImages = await _picker.pickMultiImage(
        limit: remaining,
        maxWidth: 1600,
        imageQuality: 80,
      );
    }
    if (!mounted || pickedImages.isEmpty) return;

    cubit.addPhotos(
      pickedImages.take(remaining).map((image) => image.path).toList(),
    );
    setState(() {
      _showPhotoError = false;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    //_categoryController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    if (product != null) {
      _titleController.text = product.title;
      _priceController.text = product.price % 1 == 0
          ? product.price.toInt().toString()
          : product.price.toString();
      _descriptionController.text = product.description ?? '';
      _selectedCategory = AppCategories.values.contains(product.category)
          ? product.category
          : null;
      // _photos = product.images
      //     .map((image) => ProductPhoto(url: image))
      //     .toList();
    }
  }

  final _formKey = GlobalKey<FormState>();
  String? _selectedCategory;

  void _submit() {
    final isFormValid = _formKey.currentState!.validate();
    final cubit = context.read<ProductFormCubit>();
    final hasPhotos = cubit.state.photos.isNotEmpty;
    setState(() {
      _showPhotoError = !hasPhotos;
    });
    if (!isFormValid || !hasPhotos) {
      return;
    }
    cubit.submit(
      title: _titleController.text.trim(),
      price: double.parse(_priceController.text),
      category: _selectedCategory,
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductFormCubit, ProductFormState>(
      listenWhen: (previous, current) => previous.status != current.status,

      listener: (context, state) {
        if (state.status == ProductFormStatus.success) {
          context.pop(true);
        }
        if (state.status == ProductFormStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Something went wrong'),
            ),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<ProductFormCubit>();

        return PopScope(
          canPop: state.status != ProductFormStatus.submitting,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBackAppBar(
              title: isEditMode ? 'Edit Product' : 'Add Product',
              subtitle: 'Fill in the details below',
            ),

            body: SafeArea(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                        child: Column(
                          children: [
                            PhotoPickerSection(
                              photos: state.photos,
                              coverIndex: state.coverIndex,
                              onAdd: _pickPhotos,
                              onRemove: (index) => cubit.removePhoto(index),
                              onSetCover: (index) => cubit.setCover(index),
                              onRetry: (index) => _submit(),
                              maxPhotos: ProductFormCubit.maxPhotos,
                              errorText: _showPhotoError
                                  ? "Add at least one photo"
                                  : null,
                            ),
                            const Gap(24),
                            AppTextField(
                              label: 'Product Title',
                              hintText: 'Enter product title',
                              controller: _titleController,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Title is required';
                                }
                                return null;
                              },
                            ),

                            Gap(16),

                            AppDropdownField(
                              label: 'Category',
                              hintText: 'Select category',
                              items: AppCategories.values,
                              value: _selectedCategory,
                              onChanged: (value) {
                                setState(() {
                                  _selectedCategory = value;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Category is required';
                                }
                                return null;
                              },
                            ),

                            Gap(16),
                            AppTextField(
                              label: 'Price (EGP)',
                              hintText: 'Enter product Price (EGP)',
                              controller: _priceController,
                              keyboardType: TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              validator: (value) {
                                final price = double.tryParse(value ?? '');
                                if (price == null || price <= 0) {
                                  return 'Enter a valid price';
                                }
                                return null;
                              },
                            ),
                            Gap(16),
                            AppTextField(
                              label: 'Description',
                              hintText:
                                  'Describe condition, dimensions, pickup notes...',
                              controller: _descriptionController,
                              keyboardType: TextInputType.multiline,
                              minLines: 4,
                              maxLines: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: AppButton(
                        label: isEditMode ? 'Save Changes' : 'Publish',
                        onPressed: _submit,
                        isLoading: state.status == ProductFormStatus.submitting,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
