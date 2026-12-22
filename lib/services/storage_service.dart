import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickAndUploadProfileImage() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    // Pick an image from the device
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    // User cancelled image selection
    if (image == null) {
      return null;
    }

    // Read image bytes (works with Flutter Web)
    final bytes = await image.readAsBytes();

    // Create a unique storage path
    final storageRef = _storage.ref().child(
      'profile_images/${user.uid}/${DateTime.now().millisecondsSinceEpoch}.jpg',
    );

    // Upload image
    await storageRef.putData(
      bytes,
      SettableMetadata(contentType: image.mimeType ?? 'image/jpeg'),
    );

    // Get uploaded image URL
    return await storageRef.getDownloadURL();
  }
}
