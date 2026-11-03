import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';

/// Service responsible for uploading and managing profile pictures in Supabase Storage.
class AvatarUploadService {
  static const String bucketName = 'avatars';

  /// Uploads avatar [bytes] to the Supabase Storage 'avatars' bucket
  /// and returns the public CDN URL of the uploaded image.
  static Future<String> uploadAvatar({
    required Uint8List bytes,
    required String userId,
    String fileExtension = 'jpg',
  }) async {
    final client = SupabaseConfig.client;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final sanitizedUserId = userId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final filePath = 'user_${sanitizedUserId}_$timestamp.$fileExtension';

    final mimeType = fileExtension == 'png'
        ? 'image/png'
        : (fileExtension == 'webp' ? 'image/webp' : 'image/jpeg');

    try {
      await client.storage.from(bucketName).uploadBinary(
            filePath,
            bytes,
            fileOptions: FileOptions(
              contentType: mimeType,
              upsert: true,
            ),
          );

      final publicUrl = client.storage.from(bucketName).getPublicUrl(filePath);
      debugPrint('[AvatarUploadService] Upload successful: $publicUrl');
      return publicUrl;
    } catch (e) {
      debugPrint('[AvatarUploadService] Upload error: $e');
      rethrow;
    }
  }
}
