import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mual_nauli/core/utils/category_utils.dart';
import 'package:mual_nauli/core/utils/currency_utils.dart';
import 'package:mual_nauli/core/utils/image_storage_utils.dart';
import 'package:mual_nauli/core/utils/password_utils.dart';
import 'package:mual_nauli/core/utils/phone_utils.dart';
import 'package:path/path.dart' as p;

void main() {
  group('PhoneUtils', () {
    test('normalizes 08xx numbers with separators to 628xx', () {
      expect(PhoneUtils.normalize('0812-3456-7890'), '6281234567890');
      expect(PhoneUtils.normalize('+62 812 3456 7890'), '6281234567890');
      expect(PhoneUtils.normalize('081234567'), '6281234567');
    });

    test('validates minimum 9 digits after normalization', () {
      expect(PhoneUtils.isValid('08123456'), isTrue); // 628123456 -> 9 digits
      expect(PhoneUtils.isValid('0812345'), isFalse); // 62812345 -> 8 digits
      expect(PhoneUtils.isValid('abc'), isFalse);
    });

    test('builds valid WhatsApp URI', () {
      final uri = PhoneUtils.buildWhatsAppUri(
        sellerPhone: '0812-3456-7890',
        sellerName: 'Kelompok Tani Mual Nauli',
        productName: 'Beras Pandan Wangi',
      );
      expect(uri.scheme, 'https');
      expect(uri.host, 'wa.me');
      expect(uri.path, '/6281234567890');
      expect(
        uri.queryParameters['text'],
        'Halo Kelompok Tani Mual Nauli, saya tertarik dengan Beras Pandan Wangi.',
      );
    });
  });

  group('CurrencyUtils', () {
    test('formats Rupiah with dot thousand separator and 0 decimals', () {
      expect(CurrencyUtils.rupiah(0), 'Rp 0');
      expect(CurrencyUtils.rupiah(500), 'Rp 500');
      expect(CurrencyUtils.rupiah(15000), 'Rp 15.000');
      expect(CurrencyUtils.rupiah(1250000), 'Rp 1.250.000');
      expect(CurrencyUtils.rupiah(15000.4), 'Rp 15.000');
    });
  });

  group('CategoryUtils', () {
    test('maps category keys to Indonesian labels with fallback', () {
      expect(CategoryUtils.label('bibit'), 'Bibit padi');
      expect(CategoryUtils.label('gabah'), 'Gabah');
      expect(CategoryUtils.label('beras'), 'Beras');
      expect(CategoryUtils.label('lain'), 'Lainnya');
    });
  });

  group('PasswordUtils', () {
    test('hashes password with PBKDF2-HMAC-SHA256 in salt:hash format and verifies', () {
      final hash1 = PasswordUtils.hash('felix123');
      final hash2 = PasswordUtils.hash('felix123');

      expect(hash1, isNot('felix123'));
      expect(hash1.split(':').length, 2);
      expect(hash1, isNot(hash2)); // Random salt per hash
      expect(PasswordUtils.verify('felix123', hash1), isTrue);
      expect(PasswordUtils.verify('felix123', hash2), isTrue);
      expect(PasswordUtils.verify('salah123', hash1), isFalse);
      expect(PasswordUtils.verify('felix123', 'felix123'), isFalse);
    });
  });

  group('ImageStorageUtils', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('mual_nauli_img_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('rejects photo larger than 3 MB', () async {
      final largeFile = File(p.join(tempDir.path, 'large.jpg'));
      final bytes = List<int>.filled(3 * 1024 * 1024 + 10, 0);
      bytes[0] = 0xFF;
      bytes[1] = 0xD8;
      bytes[2] = 0xFF;
      await largeFile.writeAsBytes(bytes);

      await expectLater(
        () => ImageStorageUtils.validateImageFile(largeFile),
        throwsA(
          isA<ImageValidationException>().having(
            (e) => e.message,
            'message',
            'Ukuran foto maksimal 3 MB.',
          ),
        ),
      );
    });

    test('rejects unsupported file extension/format', () async {
      final badFile = File(p.join(tempDir.path, 'notes.txt'));
      await badFile.writeAsString('bukan gambar');

      await expectLater(
        () => ImageStorageUtils.validateImageFile(badFile),
        throwsA(isA<ImageValidationException>()),
      );
    });

    test('accepts valid PNG <= 3 MB and copies to permanent uploads dir', () async {
      final pngFile = File(p.join(tempDir.path, 'sample.png'));
      await pngFile.writeAsBytes([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // PNG header
        0x00, 0x00, 0x00, 0x0D,
      ]);

      final appDocsDir = Directory(p.join(tempDir.path, 'app_docs'));
      final savedPath = await ImageStorageUtils.savePermanentImage(
        pngFile,
        baseDirOverride: appDocsDir,
      );

      expect(File(savedPath).existsSync(), isTrue);
      expect(savedPath.endsWith('.png'), isTrue);
      expect(savedPath.contains('uploads'), isTrue);
    });
  });
}
