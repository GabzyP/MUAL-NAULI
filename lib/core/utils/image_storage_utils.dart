import 'dart:io';
import 'dart:math';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../config/supabase_config.dart';

class ImageValidationException implements Exception {
  final String message;
  const ImageValidationException(this.message);

  @override
  String toString() => message;
}

/// Validasi foto produk (JPG/PNG/WebP, maks 3 MB), penyimpanan lokal,
/// dan unggah/hapus foto pada Supabase Storage bucket `product-photos`.
class ImageStorageUtils {
  ImageStorageUtils._();

  static const int maxFileSizeBytes = 3 * 1024 * 1024; // 3 MB

  static const Set<String> _allowedExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
  };

  static bool isRemoteUrl(String? path) {
    if (path == null) return false;
    final trimmed = path.trim().toLowerCase();
    return trimmed.startsWith('https://') || trimmed.startsWith('http://');
  }

  /// Memvalidasi ekstensi dan ukuran file foto.
  /// Melempar [ImageValidationException] dengan pesan Bahasa Indonesia jika tidak valid.
  static Future<String> validateImageFile(File file) async {
    if (!await file.exists()) {
      throw const ImageValidationException('Foto gagal diunggah.');
    }

    final size = await file.length();
    if (size > maxFileSizeBytes) {
      throw const ImageValidationException('Ukuran foto maksimal 3 MB.');
    }

    final ext = p.extension(file.path).toLowerCase();
    final detectedExt = await _detectExtensionFromHeader(file);

    if (detectedExt != null) {
      return detectedExt;
    }

    if (!_allowedExtensions.contains(ext)) {
      throw const ImageValidationException(
        'Format foto harus JPG, PNG, atau WebP.',
      );
    }

    return ext == '.jpeg' ? 'jpg' : ext.substring(1);
  }

  /// Mengunggah foto tervalidasi ke Supabase Storage bucket `product-photos`
  /// pada folder `<userId>/<random_hex>.<ext>` dan mengembalikan URL publiknya.
  static Future<String> uploadProductImage({
    required File sourceFile,
    required String userId,
    sb.SupabaseClient? client,
  }) async {
    final ext = await validateImageFile(sourceFile);
    final bytes = await sourceFile.readAsBytes();
    final objectPath = '$userId/${_randomHex(16)}.$ext';
    final contentType = _mimeTypeForExtension(ext);

    final storage = (client ?? sb.Supabase.instance.client)
        .storage
        .from(SupabaseConfig.productPhotosBucket);

    try {
      await storage.uploadBinary(
        objectPath,
        bytes,
        fileOptions: sb.FileOptions(
          contentType: contentType,
          cacheControl: '3600',
          upsert: false,
        ),
      );
      return storage.getPublicUrl(objectPath);
    } on sb.StorageException catch (e) {
      throw ImageValidationException(
        'Gagal mengunggah foto ke server: ${e.message}',
      );
    }
  }

  /// Menghapus foto produk lama dari Supabase Storage jika merupakan URL bucket ini.
  static Future<void> deleteRemoteProductImage(
    String? publicUrl, {
    sb.SupabaseClient? client,
  }) async {
    final objectPath = extractStorageObjectPath(publicUrl);
    if (objectPath == null) return;
    try {
      await (client ?? sb.Supabase.instance.client)
          .storage
          .from(SupabaseConfig.productPhotosBucket)
          .remove([objectPath]);
    } catch (_) {
      // Abaikan jika objek sudah dihapus atau tidak dapat diakses
    }
  }

  /// Mengekstrak path objek relatif dari URL publik bucket `product-photos`.
  static String? extractStorageObjectPath(String? publicUrl) {
    if (publicUrl == null || publicUrl.trim().isEmpty) return null;
    final marker =
        '/storage/v1/object/public/${SupabaseConfig.productPhotosBucket}/';
    final index = publicUrl.indexOf(marker);
    if (index == -1) return null;
    final rawPath = publicUrl.substring(index + marker.length).split('?').first;
    if (rawPath.isEmpty) return null;
    return Uri.decodeComponent(rawPath);
  }

  /// Menyalin foto dari cache ke `<app_documents_dir>/uploads/<random_hex>.<ext>`.
  /// Disediakan untuk utilitas lokal & pengujian unit.
  static Future<String> savePermanentImage(
    File sourceFile, {
    Directory? baseDirOverride,
  }) async {
    final ext = await validateImageFile(sourceFile);
    final baseDir = baseDirOverride ?? await getApplicationDocumentsDirectory();
    final uploadsDir = Directory(p.join(baseDir.path, 'uploads'));
    if (!await uploadsDir.exists()) {
      await uploadsDir.create(recursive: true);
    }

    final fileName = '${_randomHex(16)}.$ext';
    final destinationPath = p.join(uploadsDir.path, fileName);
    await sourceFile.copy(destinationPath);
    return destinationPath;
  }

  /// Menghapus file foto lama (baik lokal maupun Supabase Storage) secara aman.
  static Future<void> deleteImageIfExists(
    String? filePath, {
    sb.SupabaseClient? client,
  }) async {
    if (filePath == null || filePath.trim().isEmpty) return;
    if (isRemoteUrl(filePath)) {
      await deleteRemoteProductImage(filePath, client: client);
      return;
    }
    final file = File(filePath);
    if (await file.exists()) {
      try {
        await file.delete();
      } catch (_) {
        // Abaikan jika file sudah tidak dapat diakses
      }
    }
  }

  static String _mimeTypeForExtension(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'jpg':
      default:
        return 'image/jpeg';
    }
  }

  static Future<String?> _detectExtensionFromHeader(File file) async {
    try {
      final raf = await file.open();
      try {
        final header = await raf.read(12);
        if (header.length >= 3 &&
            header[0] == 0xFF &&
            header[1] == 0xD8 &&
            header[2] == 0xFF) {
          return 'jpg';
        }
        if (header.length >= 8 &&
            header[0] == 0x89 &&
            header[1] == 0x50 &&
            header[2] == 0x4E &&
            header[3] == 0x47) {
          return 'png';
        }
        if (header.length >= 12 &&
            header[0] == 0x52 &&
            header[1] == 0x49 &&
            header[2] == 0x46 &&
            header[3] == 0x46 &&
            header[8] == 0x57 &&
            header[9] == 0x45 &&
            header[10] == 0x42 &&
            header[11] == 0x50) {
          return 'webp';
        }
      } finally {
        await raf.close();
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static String _randomHex(int byteLength) {
    final random = Random.secure();
    final buffer = StringBuffer();
    for (int i = 0; i < byteLength; i++) {
      buffer.write(random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
