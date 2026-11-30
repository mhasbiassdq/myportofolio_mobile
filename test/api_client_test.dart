import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  const baseUrl = 'http://localhost:8000';

  group('ApiClient Experience & Auth', () {
    test(
      'getExperiences mengembalikan daftar Experience saat HTTP 200',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.toString(), '$baseUrl/api/v1/experiences/');
          expect(request.headers['Accept'], 'application/json');

          return http.Response(
            jsonEncode([
              {
                'id': '11111111-1111-1111-1111-111111111111',
                'title': 'Software Engineer Intern',
                'description':
                    'Membangun layanan API dengan Django REST Framework.',
                'category': 'internship',
                'thumbnail': '',
                'started_at': '2026-06-01',
                'ended_at': null,
                'is_ongoing': true,
              },
            ]),
            200,
          );
        });

        final apiClient = ApiClient(client: mockClient, baseUrl: baseUrl);
        final experiences = await apiClient.getExperiences();

        expect(experiences, hasLength(1));
        expect(experiences.first.title, 'Software Engineer Intern');
        expect(experiences.first.isOngoing, isTrue);
        expect(experiences.first.endedAt, isNull);
      },
    );

    test(
      'getExperiences melempar ApiException saat server merespons 500',
      () async {
        final mockClient = MockClient((_) async {
          return http.Response('Internal Server Error', 500);
        });

        final apiClient = ApiClient(client: mockClient, baseUrl: baseUrl);

        expect(
          apiClient.getExperiences,
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
          ),
        );
      },
    );

    test(
      'createExperience mengirim header Token dan mengembalikan data 201',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.toString(), '$baseUrl/api/v1/experiences/');
          expect(request.headers['Authorization'], 'Token secret-token-123');

          final payload = jsonDecode(request.body) as Map<String, dynamic>;
          expect(payload.containsKey('id'), isFalse);
          expect(payload.containsKey('is_ongoing'), isFalse);
          expect(payload['title'], 'Asisten Dosen PBP');
          expect(payload['started_at'], '2026-08-15');

          return http.Response(
            jsonEncode({
              'id': '22222222-2222-2222-2222-222222222222',
              'title': 'Asisten Dosen PBP',
              'description': 'Membimbing sesi lab Flutter dan Django.',
              'category': 'part-time',
              'thumbnail': '',
              'started_at': '2026-08-15',
              'ended_at': '2026-12-20',
              'is_ongoing': false,
            }),
            201,
          );
        });

        final apiClient = ApiClient(client: mockClient, baseUrl: baseUrl);
        final draft = Experience(
          id: 'id-sementara-yang-harus-diabaikan',
          title: 'Asisten Dosen PBP',
          description: 'Membimbing sesi lab Flutter dan Django.',
          category: 'part-time',
          startedAt: DateTime(2026, 8, 15),
          endedAt: DateTime(2026, 12, 20),
        );

        final created = await apiClient.createExperience(
          draft,
          token: 'secret-token-123',
        );

        expect(created.id, '22222222-2222-2222-2222-222222222222');
        expect(created.title, 'Asisten Dosen PBP');
      },
    );

    test(
      'createExperience melempar ApiException 401 saat token tidak valid',
      () async {
        final mockClient = MockClient((_) async {
          return http.Response(jsonEncode({'detail': 'Invalid token.'}), 401);
        });

        final apiClient = ApiClient(client: mockClient, baseUrl: baseUrl);
        final draft = Experience(
          title: 'Research Assistant',
          description: 'Eksperimen data.',
          startedAt: DateTime(2026, 5, 1),
        );

        expect(
          () => apiClient.createExperience(draft, token: 'expired-token'),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
          ),
        );
      },
    );

    test(
      'deleteExperience mengirim DELETE terautentikasi dan selesai saat 204',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'DELETE');
          expect(
            request.url.toString(),
            '$baseUrl/api/v1/experiences/22222222-2222-2222-2222-222222222222/',
          );
          expect(request.headers['Authorization'], 'Token secret-token-123');
          return http.Response('', 204);
        });

        final apiClient = ApiClient(client: mockClient, baseUrl: baseUrl);

        await expectLater(
          apiClient.deleteExperience(
            '22222222-2222-2222-2222-222222222222',
            token: 'secret-token-123',
          ),
          completes,
        );
      },
    );

    test(
      'obtainToken mengembalikan string token saat kredensial valid',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.toString(), '$baseUrl/api/v1/auth/token/');
          return http.Response(jsonEncode({'token': 'abc-token-999'}), 200);
        });

        final apiClient = ApiClient(client: mockClient, baseUrl: baseUrl);
        final token = await apiClient.obtainToken('hasbi', 'rahasia');

        expect(token, 'abc-token-999');
      },
    );
  });
}
