import 'package:flutter/foundation.dart';
import 'api_service.dart';
import 'utils.dart';

/// Jumlah item di keranjang (untuk badge di bottom nav)
final ValueNotifier<int> cartCount = ValueNotifier<int>(0);

Future<void> refreshCartCount() async {
  try {
    final r = await ApiService.get(
        'keranjang.php', {'user_id': '${await currentUserId()}'});
    cartCount.value = (r['data'] as List).length;
  } catch (_) {}
}
