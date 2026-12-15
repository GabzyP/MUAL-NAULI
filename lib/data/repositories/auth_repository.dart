import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../../core/utils/phone_utils.dart';
import '../models/user_model.dart';

class AuthException implements Exception {
  final String message;
  final bool redirectToLogin;

  const AuthException(this.message, {this.redirectToLogin = false});

  @override
  String toString() => message;
}

class UnauthorizedException implements Exception {
  final String message;

  const UnauthorizedException(this.message);

  @override
  String toString() => message;
}

class ValidationException implements Exception {
  final String message;

  const ValidationException(this.message);

  @override
  String toString() => message;
}

class AuthRepository {
  final sb.SupabaseClient? _clientOverride;

  AuthRepository({sb.SupabaseClient? client}) : _clientOverride = client;

  sb.SupabaseClient get _client =>
      _clientOverride ?? sb.Supabase.instance.client;

  /// Mengembalikan pengguna aktif dari sesi Supabase Auth yang tersimpan.
  Future<UserModel?> getCurrentUser() async {
    final session = _client.auth.currentSession;
    final authUser = session?.user ?? _client.auth.currentUser;
    if (authUser == null) return null;
    return findById(authUser.id);
  }

  /// Mendaftarkan akun baru di Supabase Auth & `public.profiles` (1 role tunggal).
  Future<UserModel> register({
    required String nama,
    required String telepon,
    required String password,
  }) async {
    final trimmedName = nama.trim();
    final normalizedPhone = PhoneUtils.normalize(telepon);

    if (trimmedName.isEmpty ||
        trimmedName.length > 120 ||
        !PhoneUtils.isValid(normalizedPhone) ||
        password.length < 6) {
      throw const AuthException(
        'Lengkapi nama, nomor WhatsApp yang valid, dan kata sandi minimal 6 karakter.',
      );
    }

    try {
      final existing = await _client
          .from('profiles')
          .select('id')
          .eq('telepon', normalizedPhone)
          .limit(1);

      if ((existing as List).isNotEmpty) {
        throw const AuthException(
          'Nomor WhatsApp sudah terdaftar. Silakan masuk.',
          redirectToLogin: true,
        );
      }

      final loginEmail = _buildSyntheticEmail(normalizedPhone);
      final response = await _client.auth.signUp(
        email: loginEmail,
        password: password,
        data: {
          'nama': trimmedName,
          'telepon': normalizedPhone,
          'login_email': loginEmail,
        },
      );

      final authUser = response.user;
      if (authUser == null) {
        throw const AuthException('Gagal membuat akun. Silakan coba lagi.');
      }

      if (response.session == null) {
        throw const AuthException(
          'Pendaftaran memerlukan konfirmasi email di pengaturan Supabase Auth. '
          'Nonaktifkan "Confirm email" di Dashboard Supabase agar akun dapat langsung masuk.',
        );
      }

      // Pastikan baris profile tersedia (dibuat otomatis oleh trigger on_auth_user_created).
      var profile = await findById(authUser.id);
      if (profile == null) {
        await _client.from('profiles').upsert({
          'id': authUser.id,
          'nama': trimmedName,
          'telepon': normalizedPhone,
          'login_email': loginEmail,
        });
        profile = await findById(authUser.id);
      }

      if (profile == null) {
        throw const AuthException('Gagal memuat profil akun baru.');
      }
      return profile;
    } on AuthException {
      rethrow;
    } on sb.AuthException catch (e) {
      throw AuthException(_mapSupabaseAuthError(e.message));
    } on sb.PostgrestException catch (e) {
      if (e.code == '23505') {
        throw const AuthException(
          'Nomor WhatsApp sudah terdaftar. Silakan masuk.',
          redirectToLogin: true,
        );
      }
      throw AuthException('Gagal mendaftar: ${e.message}');
    } catch (_) {
      throw const AuthException(
        'Gagal terhubung ke server. Periksa koneksi internet Anda.',
      );
    }
  }

  /// Masuk menggunakan nomor WhatsApp (dinormalisasi 0 -> 62) atau nama/username.
  Future<UserModel> login({
    required String identifier,
    required String password,
  }) async {
    final trimmed = identifier.trim();
    if (trimmed.isEmpty || password.isEmpty) {
      throw const AuthException('Nomor WhatsApp atau kata sandi salah.');
    }

    try {
      final candidateEmails = <String>{};

      if (trimmed.contains('@')) {
        candidateEmails.add(trimmed.toLowerCase());
      }

      final normalizedPhone = PhoneUtils.normalize(trimmed);
      final List<dynamic> rows;
      if (normalizedPhone.isNotEmpty) {
        rows = await _client
            .from('profiles')
            .select('login_email')
            .or('telepon.eq.$normalizedPhone,nama.ilike.${_escapeFilter(trimmed)}')
            .limit(5);
      } else {
        rows = await _client
            .from('profiles')
            .select('login_email')
            .ilike('nama', trimmed)
            .limit(5);
      }

      for (final row in rows) {
        final email = (row as Map)['login_email'] as String?;
        if (email != null && email.trim().isNotEmpty) {
          candidateEmails.add(email.trim());
        }
      }

      if (candidateEmails.isEmpty) {
        throw const AuthException('Nomor WhatsApp atau kata sandi salah.');
      }

      for (final email in candidateEmails) {
        try {
          final response = await _client.auth.signInWithPassword(
            email: email,
            password: password,
          );
          final authUser = response.user;
          if (authUser != null) {
            final profile = await findById(authUser.id);
            if (profile != null) {
              return profile;
            }
          }
        } on sb.AuthException {
          // Coba kandidat berikutnya jika nama sama
        }
      }

      throw const AuthException('Nomor WhatsApp atau kata sandi salah.');
    } on AuthException {
      rethrow;
    } on sb.PostgrestException catch (e) {
      throw AuthException('Gagal memuat akun: ${e.message}');
    } catch (_) {
      throw const AuthException(
        'Gagal terhubung ke server. Periksa koneksi internet Anda.',
      );
    }
  }

  Future<UserModel?> findById(String id) async {
    final row = await _client
        .from('profiles')
        .select('id, nama, telepon, role, dibuat_pada')
        .eq('id', id)
        .maybeSingle();
    if (row == null) return null;
    return UserModel.fromMap(Map<String, dynamic>.from(row));
  }

  /// Memperbarui nama dan nomor WhatsApp pengguna yang sedang masuk.
  Future<UserModel> updateProfile({
    required String userId,
    required String nama,
    required String telepon,
  }) async {
    final trimmedName = nama.trim();
    final normalizedPhone = PhoneUtils.normalize(telepon);

    if (trimmedName.isEmpty || trimmedName.length > 120) {
      throw const AuthException(
        'Nama lengkap wajib diisi (maksimal 120 karakter).',
      );
    }
    if (!PhoneUtils.isValid(normalizedPhone)) {
      throw const AuthException(
        'Nomor WhatsApp tidak valid (minimal 9 digit angka).',
      );
    }

    try {
      final duplicate = await _client
          .from('profiles')
          .select('id')
          .eq('telepon', normalizedPhone)
          .neq('id', userId)
          .limit(1);

      if ((duplicate as List).isNotEmpty) {
        throw const AuthException(
          'Nomor WhatsApp sudah digunakan oleh akun lain.',
        );
      }

      final updatedRow = await _client
          .from('profiles')
          .update({
            'nama': trimmedName,
            'telepon': normalizedPhone,
          })
          .eq('id', userId)
          .select('id, nama, telepon, role, dibuat_pada')
          .single();

      return UserModel.fromMap(Map<String, dynamic>.from(updatedRow));
    } on AuthException {
      rethrow;
    } on sb.PostgrestException catch (e) {
      if (e.code == '23505') {
        throw const AuthException(
          'Nomor WhatsApp sudah digunakan oleh akun lain.',
        );
      }
      throw AuthException('Gagal memperbarui profil: ${e.message}');
    } catch (_) {
      throw const AuthException(
        'Gagal memperbarui profil. Periksa koneksi internet Anda.',
      );
    }
  }

  Future<void> logout() async {
    await _client.auth.signOut();
  }

  /// Admin: mengambil daftar seluruh akun pengguna beserta jumlah produk & pesanan.
  Future<List<UserModel>> adminListUsers({String query = ''}) async {
    try {
      final rows = await _client.rpc(
        'admin_list_users',
        params: {'p_query': query.trim()},
      );
      return (rows as List)
          .map((r) => UserModel.fromMap(Map<String, dynamic>.from(r as Map)))
          .toList();
    } on sb.PostgrestException catch (e) {
      throw UnauthorizedException(
        e.message.isNotEmpty
            ? e.message
            : 'Gagal memuat daftar pengguna.',
      );
    }
  }

  /// Admin: memperbarui nama dan nomor WhatsApp pengguna mana pun.
  Future<UserModel> adminUpdateUserProfile({
    required String targetUserId,
    required String nama,
    required String telepon,
  }) async {
    final trimmedName = nama.trim();
    final normalizedPhone = PhoneUtils.normalize(telepon);

    if (trimmedName.isEmpty || trimmedName.length > 120) {
      throw const AuthException(
        'Nama lengkap wajib diisi (maksimal 120 karakter).',
      );
    }
    if (!PhoneUtils.isValid(normalizedPhone)) {
      throw const AuthException(
        'Nomor WhatsApp tidak valid (minimal 9 digit angka).',
      );
    }

    try {
      final rows = await _client.rpc(
        'admin_update_user_profile',
        params: {
          'p_target_user_id': targetUserId,
          'p_nama': trimmedName,
          'p_telepon': normalizedPhone,
        },
      );
      final list = rows as List;
      if (list.isEmpty) {
        throw const AuthException('Akun pengguna tidak ditemukan.');
      }
      return UserModel.fromMap(Map<String, dynamic>.from(list.first as Map));
    } on AuthException {
      rethrow;
    } on sb.PostgrestException catch (e) {
      throw AuthException(
        e.message.isNotEmpty
            ? e.message
            : 'Gagal memperbarui akun pengguna.',
      );
    }
  }

  /// Admin: menghapus akun pengguna beserta seluruh produk dan pesanannya.
  Future<bool> adminDeleteUserAccount({required String targetUserId}) async {
    try {
      final result = await _client.rpc(
        'admin_delete_user_account',
        params: {'p_target_user_id': targetUserId},
      );
      return result == true;
    } on sb.PostgrestException catch (e) {
      throw AuthException(
        e.message.isNotEmpty
            ? e.message
            : 'Gagal menghapus akun pengguna.',
      );
    }
  }

  static String _buildSyntheticEmail(String normalizedPhone) {
    final random = Random.secure();
    final suffix = List<int>.generate(4, (_) => random.nextInt(256))
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    return 'u_${normalizedPhone}_$suffix@mualnauli.app';
  }

  static String _escapeFilter(String value) {
    return value.replaceAll(',', '').replaceAll('(', '').replaceAll(')', '');
  }

  static String _mapSupabaseAuthError(String rawMessage) {
    final lower = rawMessage.toLowerCase();
    if (lower.contains('already registered') ||
        lower.contains('user already exists')) {
      return 'Nomor WhatsApp sudah terdaftar. Silakan masuk.';
    }
    if (lower.contains('password')) {
      return 'Kata sandi minimal 6 karakter.';
    }
    if (lower.contains('rate limit')) {
      return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
    }
    return rawMessage;
  }
}
