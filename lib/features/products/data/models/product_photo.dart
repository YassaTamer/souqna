enum PhotoStatus { ready, uploading, error }

class ProductPhoto {
  final String? localPath;
  final String? url;
  final PhotoStatus status;

  const ProductPhoto({
    this.localPath,
    this.url,
    this.status = PhotoStatus.ready,
  }) : assert(localPath != null || url != null);

  ProductPhoto copyWith({PhotoStatus? status}) {
    return ProductPhoto(
      localPath: localPath,
      url: url,
      status: status ?? this.status,
    );
  }
}
