import 'package:eagle_motors/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('App boots into the splash screen', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.pumpWidget(const EagleMotorsApp());
    expect(find.text('Drive with Confidence'), findsOneWidget);
  });
}
