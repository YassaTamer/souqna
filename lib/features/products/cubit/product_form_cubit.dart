import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:souqna/features/products/cubit/product_form_state.dart';
import 'package:souqna/features/products/data/models/product_model.dart';
import 'package:souqna/features/products/data/models/product_photo.dart';
import 'package:souqna/features/products/data/repositories/product_repository.dart';

class ProductFormCubit extends Cubit<ProductFormState> {
  static const maxPhotos = 6;
  final String? _productId;

  final ProductRepository _repo;
  ProductFormCubit(this._repo, {ProductModel? product})
    : _productId = product?.id,
      super(
        ProductFormState(
          photos: product == null
              ? []
              : product.images
                    .map((image) => ProductPhoto(url: image))
                    .toList(),
        ),
      );

  void addPhotos(List<String> paths) {
    if (state.status == ProductFormStatus.submitting) return;
    final remaining = maxPhotos - state.photos.length;
    if (remaining <= 0) return;
    final selectedPaths = paths.take(remaining);
    final newPhotos = selectedPaths
        .map((path) => ProductPhoto(localPath: path))
        .toList();
    emit(
      state.copyWith(
        photos: [...state.photos, ...newPhotos],
        status: ProductFormStatus.editing,
      ),
    );
  }

  void removePhoto(int index) {
    if (state.status == ProductFormStatus.submitting) return;
    if (index < 0 || index >= state.photos.length) return;
    final photos = [...state.photos];
    photos.removeAt(index);
    int newCoverIndex = state.coverIndex;
    if (photos.isEmpty || newCoverIndex == index) {
      newCoverIndex = 0;
    } else if (newCoverIndex > index) {
      newCoverIndex--;
    }
    emit(
      state.copyWith(
        photos: photos,
        coverIndex: newCoverIndex,
        status: ProductFormStatus.editing,
      ),
    );
  }

  void setCover(int index) {
    if (state.status == ProductFormStatus.submitting) return;
    if (index < 0 || index >= state.photos.length) return;

    emit(state.copyWith(coverIndex: index, status: ProductFormStatus.editing));
  }

  //
  Future<void> submit({
    required String title,
    String? description,
    required double price,
    required String? category,
  }) async {
    if (state.status == ProductFormStatus.submitting) return;
    if (state.photos.isEmpty) return;
    emit(state.copyWith(status: ProductFormStatus.submitting));

    final photos = [...state.photos];
    bool uploadFailed = false;

    for (int i = 0; i < photos.length; i++) {
      final localPath = photos[i].localPath;
      if (photos[i].url != null || localPath == null) continue;

      photos[i] = photos[i].copyWith(status: PhotoStatus.uploading);
      emit(state.copyWith(photos: [...photos]));
      try {
        final url = await _repo.uploadImage(File(localPath));
        if (isClosed) return;
        photos[i] = ProductPhoto(url: url);
      } catch (e) {
        if (isClosed) return;
        photos[i] = photos[i].copyWith(status: PhotoStatus.error);
        uploadFailed = true;
      }
      emit(state.copyWith(photos: [...photos]));
    }

    if (uploadFailed) {
      emit(
        state.copyWith(
          photos: [...photos],
          status: ProductFormStatus.failure,
          errorMessage: 'تعذّر رفع بعض الصور، حاول مرة أخرى',
        ),
      );
      return;
    }

    final coverIndex = state.coverIndex;
    final images = [
      photos[coverIndex].url!,
      for (int i = 0; i < photos.length; i++)
        if (i != coverIndex) photos[i].url!,
    ];

    try {
      if (_productId == null) {
        await _repo.createProduct(
          title: title,
          description: description,
          price: price,
          category: category,
          images: images,
        );
      } else {
        await _repo.updateProduct(
          id: _productId,
          title: title,
          description: description,
          price: price,
          category: category,
          images: images,
        );
      }
      if (isClosed) return;
      emit(
        state.copyWith(photos: [...photos], status: ProductFormStatus.success),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          photos: [...photos],
          status: ProductFormStatus.failure,
          errorMessage: 'تعذّر حفظ المنتج، حاول مرة أخرى',
        ),
      );
    }
  }
}
