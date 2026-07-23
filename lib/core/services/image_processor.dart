abstract class ImageProcessor {
  Future<String> cropImage(String path);
  Future<String> compressImage(String path);
}

class ImageProcessorImpl implements ImageProcessor {
  @override
  Future<String> cropImage(String path) async {
    // Stub: Returns original path.
    // Architecture is fully ready for future image_cropper integration.
    return path;
  }

  @override
  Future<String> compressImage(String path) async {
    // Stub: Returns original path.
    // Architecture is fully ready for future flutter_image_compress integration.
    return path;
  }
}
