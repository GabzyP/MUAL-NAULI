/// Konfigurasi koneksi klien Supabase untuk aplikasi Mual Nauli.
///
/// Publishable key (`sb_publishable_...`) aman digunakan pada aplikasi klien
/// karena seluruh akses data dilindungi oleh Row Level Security (RLS) di Postgres.
/// Dapat juga di-override saat build via `--dart-define`.
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ewujgcqeznytxrbmfbwo.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_jXapiwl3kGuawHz-Pk8viQ_fpjEDMwZ',
  );

  static const String productPhotosBucket = 'product-photos';
}
