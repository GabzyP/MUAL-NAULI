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
