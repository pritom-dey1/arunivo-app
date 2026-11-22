import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';

/// Uploads doctor BMDC certificates and degree credentials to Supabase Storage
/// (`doctor-verification-docs` bucket) so the Admin Web Dashboard can inspect them.
class DoctorVerificationUploadService {
  static const String bucketName = 'doctor-verification-docs';

  static Future<String> uploadVerificationDocument({
    required Uint8List bytes,
    required String userId,
    required String docType,
    required String fileExtension,
  }) async {
    final client = SupabaseConfig.client;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final sanitizedUser = userId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final sanitizedType = docType.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final ext = fileExtension.toLowerCase();
    final safeExt =
        (ext == 'png' || ext == 'webp' || ext == 'pdf') ? ext : 'jpg';
    final filePath = '${sanitizedUser}/${sanitizedType}_$timestamp.$safeExt';

    final mimeType = safeExt == 'pdf'
        ? 'application/pdf'
        : (safeExt == 'png'
            ? 'image/png'
            : (safeExt == 'webp' ? 'image/webp' : 'image/jpeg'));

    await client.storage.from(bucketName).uploadBinary(
          filePath,
          bytes,
          fileOptions: FileOptions(
            contentType: mimeType,
            upsert: true,
          ),
        );

    final publicUrl = client.storage.from(bucketName).getPublicUrl(filePath);
    debugPrint('[DoctorVerificationUpload] Uploaded $docType -> $publicUrl');
    return publicUrl;
  }
}

