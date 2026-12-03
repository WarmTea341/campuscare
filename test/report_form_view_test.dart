import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:campuscare/controllers/report_form_controller.dart';
import 'package:campuscare/models/building_model.dart';
import 'package:campuscare/models/report_model.dart';
import 'package:campuscare/models/room_model.dart';
import 'package:campuscare/services/photo_picker_service.dart';
import 'package:campuscare/services/photo_store.dart';
import 'package:campuscare/services/report_api_service.dart';
import 'package:campuscare/services/report_photo_workflow.dart';
import 'package:campuscare/views/report_form_view.dart';

class _FakePicker implements PhotoPickerService {
  @override
  Future<Uint8List?> pick(ImageSource source) async => null;
}

class _FakeStore implements PhotoStore {
  @override
  Future<void> upload(String path, Uint8List bytes, String contentType) async {}

  @override
  Future<bool> remove(String path) async => true;

  @override
  Future<String> signedUrl(String path, {int expiresInSeconds = 3600}) async =>
      'https://signed/$path';
}

ReportFormController _registerController({ReportModel? initialReport}) {
  final api = ReportApiService(
    client: MockClient((req) async {
      final path = req.url.path;  
      if (path.endsWith('/buildings')) {
        return http.Response(
          jsonEncode([
            {'id': 'b1', 'name': 'Building A'},
          ]),
          200,
        );
      }
      if (path.endsWith('/rooms')) {
        return http.Response(
          jsonEncode([
            {'id': 'r1', 'building_id': 'b1', 'room_number': 'T-101'},
          ]),
          200,
        );
      }
      if (path.endsWith('/reports')) {
        return http.Response(
          jsonEncode([
            {
              'id': 'rep-1',
              'reporter_id': 'u1',
              'room_id': 'r1',
              'category': 'AC',
              'issue_details': ['Not Cooling'],
              'description': 'Broken unit',
              'photo_path': null,
              'status': 'Pending',
              'priority': null,
              'admin_notes': null,
              'created_at': '2026-11-19T01:00:00+00:00',
              'updated_at': '2026-11-19T01:00:00+00:00',
            },
          ]),
          200,
        );
      }
      return http.Response('[]', 200);
    }),
    baseUrl: 'https://test.supabase.co/rest/v1',
    apiKey: 'pk_test',
    getToken: () async => 'token-1',
  );

  final c = ReportFormController(
    api: api,
    photos: ReportPhotoWorkflow(api: api, store: _FakeStore()),
    picker: _FakePicker(),
    initialReport: initialReport,
  );
  Get.put<ReportFormController>(c);
  return c;
}

void main() {
  tearDown(Get.reset);

  testWidgets('create mode shows validation when submitted empty', (
    tester,
  ) async {
    _registerController();
    await tester.pumpWidget(const GetMaterialApp(home: ReportFormView()));
    await tester.pumpAndSettle();

    expect(find.text('New Report'), findsOneWidget);
    await tester.ensureVisible(find.text('Submit Report'));
    await tester.tap(find.text('Submit Report'));
    await tester.pumpAndSettle();

    expect(find.text('Select a building and room.'), findsOneWidget);
  });

  testWidgets('create mode submits valid report and pops with true', (
    tester,
  ) async {
    final c = _registerController();
    dynamic popResult;

    await tester.pumpWidget(
      GetMaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                popResult = await Get.to<dynamic>(() => const ReportFormView());
              },
              child: const Text('Open Form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Form'));
    await tester.pumpAndSettle();

    await c.selectBuilding(const BuildingModel(id: 'b1', name: 'Building A'));
    c.selectRoom(
      const RoomModel(id: 'r1', buildingId: 'b1', roomNumber: 'T-101'),
    );
    c.setCategory('AC');
    c.toggleTag('Not Cooling');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Submit Report'));
    await tester.tap(find.text('Submit Report'));
    await tester.pumpAndSettle();

    expect(popResult, true);
  });

  testWidgets(
    'edit mode prefills existing report and allows removing saved photo',
    (tester) async {
      final existing = ReportModel.fromJson({
        'id': 'rep-1',
        'reporter_id': 'u1',
        'room_id': 'r1',
        'category': 'AC',
        'issue_details': ['Not Cooling'],
        'description': 'Leaking AC',
        'photo_path': 'u1/rep-1/old.jpg',
        'status': 'Pending',
        'priority': null,
        'admin_notes': null,
        'created_at': '2026-11-19T01:00:00+00:00',
        'updated_at': '2026-11-19T01:00:00+00:00',
        'rooms': {
          'id': 'r1',
          'room_number': 'T-101',
          'buildings': {'id': 'b1', 'name': 'Building A'},
        },
      });

      _registerController(initialReport: existing);
      await tester.pumpWidget(const GetMaterialApp(home: ReportFormView()));
      await tester.pumpAndSettle();

      expect(find.text('Edit Report'), findsOneWidget);
      expect(find.text('Leaking AC'), findsOneWidget);
      expect(find.text('Existing photo attached'), findsOneWidget);

      await tester.ensureVisible(find.text('Remove'));
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();

      expect(
        find.text('Existing photo will be removed on save'),
        findsOneWidget,
      );
    },
  );
}
