import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

/// Utilitas hashing kata sandi menggunakan PBKDF2-HMAC-SHA256 dengan salt acak.
/// Format penyimpanan: `<salt_hex>:<hash_hex>`.
class PasswordUtils {
  PasswordUtils._();

  static const int _iterations = 10000;
  static const int _keyLength = 32; // 256-bit
  static const int _saltLength = 16; // 128-bit

  /// Menghasilkan hash kata sandi baru dengan salt acak yang aman secara kriptografis.
  static String hash(String password) {
    final random = Random.secure();
    final saltBytes = Uint8List.fromList(
      List<int>.generate(_saltLength, (_) => random.nextInt(256)),
    );
    final derived = _pbkdf2HmacSha256(
      password: utf8.encode(password),
      salt: saltBytes,
      iterations: _iterations,
      keyLength: _keyLength,
    );
    return '${_toHex(saltBytes)}:${_toHex(derived)}';
  }

  /// Memverifikasi kata sandi plaintext terhadap hash tersimpan (`salt:hash`).
  static bool verify(String password, String storedHash) {
    final parts = storedHash.split(':');
    if (parts.length != 2) return false;

    final saltBytes = _fromHex(parts[0]);
    final expectedBytes = _fromHex(parts[1]);
    if (saltBytes == null || expectedBytes == null) return false;
    if (saltBytes.isEmpty || expectedBytes.isEmpty) return false;

    final derived = _pbkdf2HmacSha256(
      password: utf8.encode(password),
      salt: saltBytes,
      iterations: _iterations,
      keyLength: expectedBytes.length,
    );
    return _constantTimeEquals(derived, expectedBytes);
  }

  static Uint8List _pbkdf2HmacSha256({
    required List<int> password,
    required Uint8List salt,
    required int iterations,
    required int keyLength,
  }) {
    final hmac = Hmac(sha256, password);
    const hashLen = 32;
    final numBlocks = (keyLength + hashLen - 1) ~/ hashLen;
    final output = Uint8List(numBlocks * hashLen);

    for (int block = 1; block <= numBlocks; block++) {
      final saltWithIndex = Uint8List(salt.length + 4)
        ..setRange(0, salt.length, salt)
        ..[salt.length] = (block >> 24) & 0xff
        ..[salt.length + 1] = (block >> 16) & 0xff
        ..[salt.length + 2] = (block >> 8) & 0xff
        ..[salt.length + 3] = block & 0xff;

      var u = Uint8List.fromList(hmac.convert(saltWithIndex).bytes);
      final t = Uint8List.fromList(u);

      for (int i = 1; i < iterations; i++) {
        u = Uint8List.fromList(hmac.convert(u).bytes);
        for (int j = 0; j < hashLen; j++) {
          t[j] ^= u[j];
        }
      }

      output.setRange((block - 1) * hashLen, block * hashLen, t);
    }

    return Uint8List.sublistView(output, 0, keyLength);
  }

  static bool _constantTimeEquals(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static String _toHex(Uint8List bytes) {
    final buffer = StringBuffer();
    for (final b in bytes) {
      buffer.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  static Uint8List? _fromHex(String hex) {
    if (hex.length.isOdd) return null;
    final result = Uint8List(hex.length ~/ 2);
    for (int i = 0; i < result.length; i++) {
      final byte = int.tryParse(hex.substring(i * 2, i * 2 + 2), radix: 16);
      if (byte == null) return null;
      result[i] = byte;
    }
    return result;
  }
}
