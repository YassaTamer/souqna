import 'package:souqna/features/products/data/models/product_photo.dart';

enum ProductFormStatus { editing, submitting, success, failure }

class ProductFormState {
  final List<ProductPhoto> photos;
  final int coverIndex;
  final ProductFormStatus status;
  final String? errorMessage;

  ProductFormState({
    required this.photos,
    this.coverIndex = 0,
    this.status = ProductFormStatus.editing,
    this.errorMessage,
  });
  ProductFormState copyWith({
    List<ProductPhoto>? photos,
    int? coverIndex,
    ProductFormStatus? status,
    String? errorMessage,
  }) {
    return ProductFormState(
      photos: photos ?? this.photos,
      coverIndex: coverIndex ?? this.coverIndex,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}
