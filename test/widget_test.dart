import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_mobile_login/main.dart';

void main() {
  testWidgets('Memora Photo Booth app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MemoraPhotoBoothApp());
    expect(find.text('Memora'), findsWidgets);
  });
}
