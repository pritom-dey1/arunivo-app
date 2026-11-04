import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';

/// Service responsible for uploading, updating, and cleaning up profile pictures in Supabase Storage.
class AvatarUploadService {
  static const String bucketName = 'avatars';

  /// Uploads avatar [bytes] to the Supabase Storage 'avatars' bucket,
  /// deletes any previous avatars for this user to save bucket storage,
  /// and returns the public CDN URL of the newly uploaded image.
  static Future<String> uploadAvatar({
    required Uint8List bytes,
    required String userId,
    String? oldAvatarUrl,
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
      // 1. Upload newly selected image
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

      // 2. Automatically delete old avatar file(s) for this user from the bucket
      await _deleteOldAvatars(
        sanitizedUserId: sanitizedUserId,
        currentFilePath: filePath,
        oldAvatarUrl: oldAvatarUrl,
      );

      return publicUrl;
    } catch (e) {
      debugPrint('[AvatarUploadService] Upload error: $e');
      rethrow;
    }
  }

  /// Deletes previous avatars for this user from the storage bucket.
  static Future<void> _deleteOldAvatars({
    required String sanitizedUserId,
    required String currentFilePath,
    String? oldAvatarUrl,
  }) async {
    final client = SupabaseConfig.client;
    final pathsToDelete = <String>{};

    // If an explicit oldAvatarUrl is provided, parse its storage file path
    if (oldAvatarUrl != null && oldAvatarUrl.isNotEmpty) {
      final oldPath = extractStoragePath(oldAvatarUrl);
      if (oldPath != null && oldPath != currentFilePath) {
        pathsToDelete.add(oldPath);
      }
    }

    // Also list and remove any existing files with this user's prefix
    try {
      final existingFiles = await client.storage.from(bucketName).list(
            searchOptions: SearchOptions(
              search: 'user_${sanitizedUserId}_',
            ),
          );
      for (final file in existingFiles) {
        if (file.name != currentFilePath) {
          pathsToDelete.add(file.name);
        }
      }
    } catch (listError) {
      debugPrint('[AvatarUploadService] Bucket listing notice: $listError');
    }

    if (pathsToDelete.isNotEmpty) {
      try {
        await client.storage.from(bucketName).remove(pathsToDelete.toList());
        debugPrint(
          '[AvatarUploadService] Successfully deleted ${pathsToDelete.length} old avatar(s): $pathsToDelete',
        );
      } catch (removeError) {
        debugPrint('[AvatarUploadService] Bucket removal notice: $removeError');
      }
    }
  }

  /// Extracts the relative storage path within the bucket from a full public CDN URL.
  static String? extractStoragePath(String url) {
    try {
      final uri = Uri.parse(url);
      final segments = uri.pathSegments;
      final bucketIndex = segments.indexOf(bucketName);
      if (bucketIndex != -1 && bucketIndex < segments.length - 1) {
        return Uri.decodeComponent(segments.sublist(bucketIndex + 1).join('/'));
      }
    } catch (_) {}
    return null;
  }

  /// Deletes an avatar completely from the storage bucket (e.g. when user removes their avatar).
  static Future<void> deleteAvatar({
    required String userId,
    String? avatarUrl,
  }) async {
    final sanitizedUserId = userId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    await _deleteOldAvatars(
      sanitizedUserId: sanitizedUserId,
      currentFilePath: '',
      oldAvatarUrl: avatarUrl,
    );
  }
}
