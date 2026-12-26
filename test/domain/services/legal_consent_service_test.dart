import 'dart:convert';

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AsodyaUrls', () {
    test('builds shared avatar URL strictly under /user/avatar/v1/', () {
      final Uri uri = AsodyaUrls.userAvatarUri('user-uuid-1234');
      expect(
        uri.toString(),
        'https://api.asodya.com/user/avatar/v1/user-uuid-1234',
      );
      expect(uri.path.contains('/apps/profile/'), isFalse);
      expect(() => AsodyaUrls.userAvatarUri('   '), throwsArgumentError);
    });

    test('builds canonical legal gateway endpoints', () {
      expect(
        AsodyaUrls.legalStatusUri().toString(),
        'https://api.asodya.com/apps/domain/v1/legal/status',
      );
      expect(
        AsodyaUrls.legalAcceptUri().toString(),
        'https://api.asodya.com/apps/domain/v1/legal/accept',
      );
      expect(
        AsodyaUrls.legalStatusUri(baseUrl: 'https://api.asodya.com/')
            .toString(),
        'https://api.asodya.com/apps/domain/v1/legal/status',
      );
    });

    test('builds canonical Support URIs with optional app prefill', () {
      expect(
        AsodyaUrls.supportUri().toString(),
        'https://supports.asodya.com',
      );
      expect(
        AsodyaUrls.supportUri(app: AsodyaAppId.tasks).toString(),
        'https://supports.asodya.com?app=tasks',
      );
      expect(
        AsodyaUrls.supportUri(app: AsodyaAppId.asodya).toString(),
        'https://supports.asodya.com',
      );
      expect(
        AsodyaUrls.supportUri(app: AsodyaAppId.supports).toString(),
        'https://supports.asodya.com',
      );
      expect(
        AsodyaUrls.supportUri(appSlug: 'asodya').toString(),
        'https://supports.asodya.com',
      );
    });

    test('detects native platforms strictly excluding web', () {
      expect(
        AsodyaUrls.isNativePlatform(
          platformOverride: TargetPlatform.android,
          isWebOverride: false,
        ),
        isTrue,
      );
      expect(
        AsodyaUrls.isNativePlatform(
          platformOverride: TargetPlatform.iOS,
          isWebOverride: false,
        ),
        isTrue,
      );
      expect(
        AsodyaUrls.isNativePlatform(
          platformOverride: TargetPlatform.linux,
          isWebOverride: false,
        ),
        isTrue,
      );
      expect(
        AsodyaUrls.isNativePlatform(
          platformOverride: TargetPlatform.macOS,
          isWebOverride: false,
        ),
        isTrue,
      );
      expect(
        AsodyaUrls.isNativePlatform(
          platformOverride: TargetPlatform.android,
          isWebOverride: true,
        ),
        isFalse,
      );
    });
  });

  group('LegalConsentAdapter and LegalConsentService', () {
    test(
      'persists pre-login acceptance locally and syncs after sign-in via status and accept',
      () async {
        final InMemoryAsodyaKeyValueStore store = InMemoryAsodyaKeyValueStore();
        final List<http.Request> recordedRequests = <http.Request>[];

        final MockClient client = MockClient((http.Request request) async {
          recordedRequests.add(request);
          if (request.method == 'GET' &&
              request.url.path == '/apps/domain/v1/legal/status') {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'message': <String, dynamic>{
                  'code': 'legal_status_retrieved',
                  'text': 'Legal acceptance status retrieved.',
                },
                'data': <String, dynamic>{
                  'terms_of_service': <String, dynamic>{
                    'accepted': false,
                    'version': null,
                    'accepted_at': null,
                    'current_version': '2026-09-14',
                  },
                  'privacy_policy': <String, dynamic>{
                    'accepted': false,
                    'version': null,
                    'accepted_at': null,
                    'current_version': '2026-09-14',
                  },
                },
              }),
              200,
              headers: const <String, String>{
                'content-type': 'application/json',
              },
            );
          }

          if (request.method == 'POST' &&
              request.url.path == '/apps/domain/v1/legal/accept') {
            final Map<String, dynamic> body =
                jsonDecode(request.body) as Map<String, dynamic>;
            final String docType = body['document_type'] as String;
            expect(request.headers['X-CSRF-Token'], 'csrf-test-token');
            expect(request.headers['Authorization'], 'Bearer test-session');
            return http.Response(
              jsonEncode(<String, dynamic>{
                'message': <String, dynamic>{
                  'code': 'legal_accepted',
                  'text': 'Accepted $docType.',
                },
                'data': <String, dynamic>{
                  'accepted': true,
                  'version': '2026-09-14',
                  'accepted_at': '2026-12-26T20:00:00+00:00',
                  'current_version': '2026-09-14',
                },
              }),
              200,
              headers: const <String, String>{
                'content-type': 'application/json',
              },
            );
          }

          return http.Response('Not found', 404);
        });

        final LegalConsentAdapter adapter = LegalConsentAdapter(
          store: store,
          httpClient: client,
          headersProvider: () async => const <String, String>{
            'Authorization': 'Bearer test-session',
          },
          csrfTokenProvider: () async => 'csrf-test-token',
        );
        final LegalConsentService service =
            LegalConsentService(adapter: adapter);

        // Step 1: Pre-login acceptance stored locally with synced: false.
        final AsodyaLocalLegalConsent saved =
            await service.recordPreLoginAcceptance(
          termsOfService: true,
          privacyPolicy: true,
        );
        expect(saved.anonAcknowledged, isTrue);
        expect(saved.termsOfService, isTrue);
        expect(saved.privacyPolicy, isTrue);
        expect(saved.synced, isFalse);
        expect(store.snapshot[LegalConsentAdapter.anonAcknowledgedKey], 'true');

        final Map<String, dynamic> rawRecord = jsonDecode(
          store.snapshot[LegalConsentAdapter.consentRecordKey]!,
        ) as Map<String, dynamic>;
        expect(rawRecord['terms_of_service'], isTrue);
        expect(rawRecord['privacy_policy'], isTrue);
        expect(rawRecord['synced'], isFalse);

        // Step 2: Post-login sync calls GET status then POST accept for both docs.
        final AsodyaLegalSyncResult syncResult =
            await service.syncAfterSignIn();
        expect(syncResult.synced, isTrue);
        expect(syncResult.wasAlreadySynced, isFalse);
        expect(syncResult.needsUserAcceptance, isFalse);
        expect(
          syncResult.syncedDocuments,
          <String>['terms_of_service', 'privacy_policy'],
        );
        expect(syncResult.pendingDocuments, isEmpty);
        expect(recordedRequests.length, 3);
        expect(recordedRequests[0].method, 'GET');
        expect(
          recordedRequests[0].url.toString(),
          'https://api.asodya.com/apps/domain/v1/legal/status',
        );
        expect(recordedRequests[1].method, 'POST');
        expect(
          recordedRequests[1].url.toString(),
          'https://api.asodya.com/apps/domain/v1/legal/accept',
        );
        expect(recordedRequests[2].method, 'POST');

        // Step 3: Local record now reports synced: true.
        final AsodyaLocalLegalConsent? afterSync =
            await service.readLocalConsent();
        expect(afterSync, isNotNull);
        expect(afterSync!.synced, isTrue);
        expect(afterSync.termsOfService, isTrue);
        expect(afterSync.privacyPolicy, isTrue);
      },
    );

    test(
      'skips redundant POST calls when backend already accepted documents',
      () async {
        final InMemoryAsodyaKeyValueStore store = InMemoryAsodyaKeyValueStore();
        final List<String> methods = <String>[];

        final MockClient client = MockClient((http.Request request) async {
          methods.add(request.method);
          return http.Response(
            jsonEncode(<String, dynamic>{
              'message': 'Legal acceptance status retrieved',
              'data': <String, dynamic>{
                'terms_of_service': <String, dynamic>{
                  'accepted': true,
                  'version': '2026-09-14',
                  'accepted_at': '2026-10-01T12:00:00Z',
                  'current_version': '2026-09-14',
                },
                'privacy_policy': <String, dynamic>{
                  'accepted': true,
                  'version': '2026-09-14',
                  'accepted_at': '2026-10-01T12:00:00Z',
                  'current_version': '2026-09-14',
                },
              },
            }),
            200,
          );
        });

        final LegalConsentService service = LegalConsentService(
          adapter: LegalConsentAdapter(store: store, httpClient: client),
        );
        await service.recordPreLoginAcceptance();

        final AsodyaLegalSyncResult result = await service.syncAfterSignIn();
        expect(result.synced, isTrue);
        expect(result.wasAlreadySynced, isTrue);
        expect(result.syncedDocuments, isEmpty);
        expect(methods, <String>['GET']);

        final AsodyaLocalLegalConsent? local = await service.readLocalConsent();
        expect(local?.synced, isTrue);
      },
    );

    test(
      'flags needsUserAcceptance when backend bumps version after prior sync',
      () async {
        final InMemoryAsodyaKeyValueStore store = InMemoryAsodyaKeyValueStore();
        int postCount = 0;

        final MockClient client = MockClient((http.Request request) async {
          if (request.method == 'POST') {
            postCount++;
          }
          return http.Response(
            jsonEncode(<String, dynamic>{
              'message': 'Legal acceptance status retrieved',
              'data': <String, dynamic>{
                'terms_of_service': <String, dynamic>{
                  'accepted': false,
                  'version': '2026-09-14',
                  'accepted_at': '2026-10-01T12:00:00Z',
                  'current_version': '2027-01-01',
                },
                'privacy_policy': <String, dynamic>{
                  'accepted': true,
                  'version': '2026-09-14',
                  'accepted_at': '2026-10-01T12:00:00Z',
                  'current_version': '2026-09-14',
                },
              },
            }),
            200,
          );
        });

        final LegalConsentAdapter adapter =
            LegalConsentAdapter(store: store, httpClient: client);
        await adapter.writeLocalConsent(
          const AsodyaLocalLegalConsent(
            anonAcknowledged: true,
            termsOfService: true,
            privacyPolicy: true,
            synced: true,
          ),
        );
        final LegalConsentService service =
            LegalConsentService(adapter: adapter);

        final AsodyaLegalSyncResult result = await service.syncAfterSignIn();
        expect(result.synced, isFalse);
        expect(result.needsUserAcceptance, isTrue);
        expect(result.pendingDocuments, <String>['terms_of_service']);
        expect(postCount, 0);
      },
    );

    test(
      'rejects unsupported document type and parses Rule 28 Option 2 errors',
      () async {
        final MockClient client = MockClient((http.Request request) async {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'message': <String, dynamic>{
                'code': 'authentication_required',
                'text': 'Authentication is required.',
                'details': <String, dynamic>{'route': '/legal/status'},
              },
              'data': null,
            }),
            401,
          );
        });

        final LegalConsentAdapter adapter =
            LegalConsentAdapter(httpClient: client);

        expect(
          () => adapter.acceptRemoteDocument('bogus'),
          throwsArgumentError,
        );

        await expectLater(
          adapter.fetchRemoteStatus(),
          throwsA(
            isA<AsodyaLegalConsentException>()
                .having((AsodyaLegalConsentException e) => e.statusCode,
                    'statusCode', 401)
                .having((AsodyaLegalConsentException e) => e.code, 'code',
                    'authentication_required')
                .having((AsodyaLegalConsentException e) => e.message, 'message',
                    'Authentication is required.'),
          ),
        );
      },
    );

    test(
      'posts only missing document on partial remote acceptance and supports direct acceptDocument',
      () async {
        final InMemoryAsodyaKeyValueStore store = InMemoryAsodyaKeyValueStore();
        final List<String> postedDocs = <String>[];

        final MockClient client = MockClient((http.Request request) async {
          if (request.method == 'GET') {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'message': 'Legal acceptance status retrieved',
                'data': <String, dynamic>{
                  'terms_of_service': <String, dynamic>{
                    'accepted': true,
                    'version': '2026-09-14',
                    'accepted_at': '2026-10-01T12:00:00Z',
                    'current_version': '2026-09-14',
                  },
                  'privacy_policy': <String, dynamic>{
                    'accepted': false,
                    'version': null,
                    'accepted_at': null,
                    'current_version': '2026-09-14',
                  },
                },
              }),
              200,
            );
          }
          final Map<String, dynamic> body =
              jsonDecode(request.body) as Map<String, dynamic>;
          postedDocs.add(body['document_type'] as String);
          return http.Response(
            jsonEncode(<String, dynamic>{
              'message': 'Accepted',
              'data': <String, dynamic>{
                'accepted': true,
                'version': '2026-09-14',
                'accepted_at': '2026-12-26T20:00:00Z',
                'current_version': '2026-09-14',
              },
            }),
            200,
          );
        });

        final LegalConsentService service = LegalConsentService(
          adapter: LegalConsentAdapter(store: store, httpClient: client),
        );
        await service.recordPreLoginAcceptance();
        final AsodyaLegalSyncResult result = await service.syncAfterSignIn();

        expect(result.synced, isTrue);
        expect(postedDocs, <String>['privacy_policy']);

        await service.clearLocalConsent();
        expect(await service.hasLocalAcceptance(), isFalse);

        final AsodyaLegalDocumentStatus acceptedStatus = await service
            .acceptDocument(AsodyaLegalDocumentType.termsOfService);
        expect(acceptedStatus.accepted, isTrue);
        expect((await service.readLocalConsent())?.termsOfService, isTrue);
      },
    );
  });
}
