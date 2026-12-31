import 'package:image_picker/image_picker.dart';

/// Safe image picker wrapper for asset photographs and user avatars.
class ImagePickerService {
  ImagePickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<String?> pickImage({required bool fromCamera}) async {
    try {
      final file = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1400,
        imageQuality: 85,
      );
      return file?.path;
    } catch (_) {
      return null;
    }
  }
}
