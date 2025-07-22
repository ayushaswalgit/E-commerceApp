import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseApi {
  static final supabase = Supabase.instance.client;

  static final image = supabase.storage.from('product-images');

  static Future<String?> uploadImageToSupabase(
    File file,
    String productName,
  ) async {
    final fileName = '$productName/${DateTime.now().millisecondsSinceEpoch}.jpg';

    final upload = image.upload(fileName, file);

    if (upload != null) {
      final imageUrl = image.getPublicUrl(fileName);

      return imageUrl;
    } else {
      return null;
    }
  }
}
