
import 'package:flutter_test/flutter_test.dart';
import 'package:bloodlink_campus/main.dart';

void main() {
  testWidgets('Halaman login BloodLink Campus tampil',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BloodLinkApp());

    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Masuk ke akun BloodLink Campus Anda.'),
        findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('Form login menampilkan validasi ketika kosong',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BloodLinkApp());

    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
  });
}
