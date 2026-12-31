import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_mobile_login/main.dart';

void main() {
  testWidgets('Memora Photo Booth app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MemoraPhotoBoothApp());
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('emora'), findsOneWidget);
    expect(find.text('PHOTOBOOTH'), findsOneWidget);
  });
}
