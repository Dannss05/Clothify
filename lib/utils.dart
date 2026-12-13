import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

final rupiah =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

String tgl(String iso) =>
    DateFormat('dd MMM yyyy', 'id_ID').format(DateTime.parse(iso));

int toInt(dynamic v) => int.tryParse(v.toString()) ?? 0;

Future<int> currentUserId() async =>
    (await SharedPreferences.getInstance()).getInt('user_id') ?? 0;

Future<String> currentRole() async =>
    (await SharedPreferences.getInstance()).getString('role') ?? 'customer';

String waktu(String dt) =>
    DateFormat('dd MMM yyyy • HH:mm', 'id_ID').format(DateTime.parse(dt));
