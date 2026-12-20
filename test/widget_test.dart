import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dovizpro/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('DövizPro ana ekranı açılır', (tester) async {
    await tester.pumpWidget(const DovizProApp());
    await tester.pump();
    expect(find.text('DövizPro'), findsOneWidget);
    expect(find.text('PİYASANIN NABZI'), findsOneWidget);
  });
}
