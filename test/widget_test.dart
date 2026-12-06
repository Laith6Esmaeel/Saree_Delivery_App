import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:saree_captain_app/core/network/dio_client.dart';
import 'package:saree_captain_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Saree Captain App initializes successfully', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final dioClient = DioClient(prefs);

    await tester.pumpWidget(SareeCaptainApp(prefs: prefs, dioClient: dioClient));
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}