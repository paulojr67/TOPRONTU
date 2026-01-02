import 'package:flutter_test/flutter_test.dart';
import 'package:prontuto/main.dart';

void main() {
  testWidgets('ProntuTO app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProntuTOApp());
    
    // Verify splash screen loads
    expect(find.text('ProntuTO'), findsOneWidget);
    expect(find.text('Gestão para Terapeutas Ocupacionais'), findsOneWidget);
  });
}
