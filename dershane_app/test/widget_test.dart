import 'package:flutter_test/flutter_test.dart';
import 'package:dershane_app/main.dart';

void main() {
  testWidgets('Giriş ekranı açılır', (tester) async {
    await tester.pumpWidget(const DershaneApp());

    expect(find.text('Giriş Yap'), findsOneWidget);
    expect(find.text('E-posta'), findsOneWidget);
    expect(find.text('Şifre'), findsOneWidget);
  });
}
