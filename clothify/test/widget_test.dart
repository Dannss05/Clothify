import 'package:flutter_test/flutter_test.dart';
import 'package:clothify/main.dart';

void main() {
  testWidgets('Splash menampilkan teks memuat', (tester) async {
    await tester.pumpWidget(const ClothifyApp());
    expect(find.text('Memuat aplikasi...'), findsOneWidget);
  });
}
