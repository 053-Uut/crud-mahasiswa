import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:crud_mahasiswa_mobile/pages/dashboard_page.dart';
import 'package:crud_mahasiswa_mobile/services/mahasiswa_service.dart';
import 'package:crud_mahasiswa_mobile/state/mahasiswa_store.dart';
import 'package:crud_mahasiswa_mobile/theme/app_theme.dart';

void main() {
  final dataApi = {
    'success': true,
    'message': 'Data mahasiswa berhasil diambil',
    'data': [
      {
        'id': 1,
        'npm': '2210012345',
        'nama': 'Ahmad Fauzi',
        'jenisKelamin': 'Laki-laki',
        'programStudi': 'Informatika',
        'semester': 3,
      },
      {
        'id': 2,
        'npm': '2210012346',
        'nama': 'Siti Aminah',
        'jenisKelamin': 'Perempuan',
        'programStudi': 'Teknik Sipil',
        'semester': 5,
      },
      {
        'id': 3,
        'npm': '2210012347',
        'nama': 'Budi Santoso',
        'jenisKelamin': 'Laki-laki',
        'programStudi': 'Informatika',
        'semester': 3,
      },
      {
        'id': 4,
        'npm': '2210012348',
        'nama': 'Dewi Lestari',
        'jenisKelamin': 'Perempuan',
        'programStudi': 'Informatika',
        'semester': 1,
      },
    ],
    'meta': {'total': 4},
  };

  MahasiswaStore buatStore() {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/mahasiswa');
      return http.Response(
        jsonEncode(dataApi),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    return MahasiswaStore(service: MahasiswaService(client: client));
  }

  testWidgets('Dashboard menghitung statistik dari respons API', (
    tester,
  ) async {
    final store = buatStore();
    await store.load();

    expect(store.items.length, 4);
    expect(store.programStudiOptions, [
      'Informatika',
      'Teknik Sipil',
      'Teknik Industri',
    ]);
    expect(store.semesterOptions, [1, 3, 5]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: DashboardPage(store: store, onSeeData: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('dashboard-total')),
        matching: find.text('4'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('dashboard-male')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('dashboard-female')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(find.text('2 prodi'), findsOneWidget);
    expect(find.text('Informatika'), findsOneWidget);
    expect(find.text('Teknik Sipil'), findsOneWidget);
    expect(find.text('3 mahasiswa'), findsOneWidget);
    expect(find.text('1 mahasiswa'), findsOneWidget);
  });
}
