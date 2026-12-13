import 'dart:convert';

import 'package:dershane_app/api/demo_api_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Demo accounts sign in and synthetic responses are read-only', () async {
    final student = DemoConfig.email('ogrenci');
    final client = DemoApiClient(load: () async => {
          'accounts': {
            student: {'status': 'ok', 'role': 'ogrenci', 'email': student},
          },
          'responses': {
            '/api/notifications/?email=$student&role=student': {'count': 1},
          },
        });
    addTearDown(client.close);
    final base = Uri.parse('https://demo.invalid/api/');
    final login = await client.post(
      base.resolve('login/'),
      body: jsonEncode({'email': student, 'password': DemoConfig.password}),
    );
    expect(jsonDecode(login.body)['role'], 'ogrenci');
    final notifications = await client.get(base.resolve('notifications/').replace(
      queryParameters: {'role': 'student', 'email': student},
    ));
    expect(jsonDecode(notifications.body)['count'], 1);
    expect((await client.post(base.resolve('student/change-password/'))).statusCode, 405);
  });
}
