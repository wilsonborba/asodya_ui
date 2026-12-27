import 'dart:convert';

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FailingKeyValueStore implements AsodyaKeyValueStore {
  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {
    throw StateError('disk full');
  }

  @override
  Future<void> remove(String key) async {}
}

void main() {
  group('AsodyaNativeOnboarding', () {
    testWidgets(
      'walks through 3 steps, enforces mandatory Privacy and Terms checkboxes, persists locally, and syncs after sign-in',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final InMemoryAsodyaKeyValueStore store = InMemoryAsodyaKeyValueStore();
        final List<String> postedDocs = <String>[];
        final MockClient mockHttp = MockClient((http.Request request) async {
          if (request.method == 'GET' &&
              request.url.path == '/apps/domain/v1/legal/status') {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'message': 'Legal acceptance status retrieved',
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
            );
          }
          if (request.method == 'POST' &&
              request.url.path == '/apps/domain/v1/legal/accept') {
            final Map<String, dynamic> body =
                jsonDecode(request.body) as Map<String, dynamic>;
            postedDocs.add(body['document_type'] as String);
            return http.Response(
              jsonEncode(<String, dynamic>{
                'message': 'Accepted',
                'data': <String, dynamic>{
                  'accepted': true,
                  'version': '2026-09-14',
                  'accepted_at': '2026-12-26T20:15:00Z',
                  'current_version': '2026-09-14',
                },
              }),
              200,
            );
          }
          return http.Response('Not found', 404);
        });

        final LegalConsentService consentService = LegalConsentService(
          adapter: LegalConsentAdapter(store: store, httpClient: mockHttp),
        );

        final List<Uri> openedLegalUris = <Uri>[];
        AsodyaLocalLegalConsent? acceptedConsent;
        bool continued = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: AsodyaNativeOnboarding(
              app: AsodyaAppId.tasks,
              legalConsentService: consentService,
              onOpenLegalUri: openedLegalUris.add,
              onConsentAccepted: (AsodyaLocalLegalConsent value) =>
                  acceptedConsent = value,
              onContinue: () => continued = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Step 1 shows clean app name without "Asodya " prefix and no decorative stripe.
        expect(find.text('Tasks'), findsOneWidget);
        expect(find.text('Asodya Tasks'), findsNothing);
        expect(find.text('Welcome to Tasks'), findsOneWidget);
        expect(find.byKey(AsodyaBadge.accentStripeKey), findsNothing);
        expect(
          find.byKey(AsodyaNativeOnboarding.skipButtonKey),
          findsOneWidget,
        );

        // Advance Step 1 -> Step 2 -> Step 3 -> Legal Gate.
        await tester.tap(find.byKey(AsodyaNativeOnboarding.nextButtonKey));
        await tester.pumpAndSettle();
        expect(find.text('Sync across your devices'), findsOneWidget);

        await tester.tap(find.byKey(AsodyaNativeOnboarding.nextButtonKey));
        await tester.pumpAndSettle();
        expect(find.text('Stay private and in control'), findsOneWidget);

        await tester.tap(find.byKey(AsodyaNativeOnboarding.nextButtonKey));
        await tester.pumpAndSettle();

        // On Legal Consent Gate: Skip is hidden, Continue is disabled, and zero decorative card stripes exist.
        expect(find.byKey(AsodyaNativeOnboarding.legalStepKey), findsOneWidget);
        expect(find.byKey(AsodyaNativeOnboarding.skipButtonKey), findsNothing);
        expect(find.byKey(AsodyaCard.accentStripeKey), findsNothing);

        final List<AnimatedContainer> initialTiles = tester
            .widgetList<AnimatedContainer>(find.byKey(AsodyaCard.surfaceKey))
            .toList();
        expect(initialTiles.length, 2);
        for (final AnimatedContainer tile in initialTiles) {
          final BoxDecoration box = tile.decoration! as BoxDecoration;
          expect(box.color, AsodyaColors.darkTokens.surfaceL1);
          expect(
            (box.border! as Border).top.color,
            AsodyaColors.darkTokens.border,
          );
        }

        AsodyaButton continueButton() => tester.widget<AsodyaButton>(
              find.byKey(AsodyaNativeOnboarding.continueButtonKey),
            );
        expect(continueButton().onPressed, isNull);

        // Tap legal links and verify canonical asodya.com URLs.
        await tester.tap(find.byKey(AsodyaNativeOnboarding.privacyLinkKey));
        await tester.tap(find.byKey(AsodyaNativeOnboarding.termsLinkKey));
        expect(
          openedLegalUris.map((Uri u) => u.toString()).toList(),
          <String>[
            'https://asodya.com/privacy-policy',
            'https://asodya.com/terms-of-service',
          ],
        );

        // Checking only Privacy Policy keeps Continue disabled and transitions border without adding a stripe.
        await tester.tap(find.byKey(AsodyaNativeOnboarding.privacyCheckboxKey));
        await tester.pumpAndSettle();
        expect(continueButton().onPressed, isNull);
        expect(find.byKey(AsodyaCard.accentStripeKey), findsNothing);

        final List<AnimatedContainer> afterPrivacyTiles = tester
            .widgetList<AnimatedContainer>(find.byKey(AsodyaCard.surfaceKey))
            .toList();
        final BoxDecoration checkedBox =
            afterPrivacyTiles.first.decoration! as BoxDecoration;
        final BoxDecoration uncheckedBox =
            afterPrivacyTiles.last.decoration! as BoxDecoration;
        expect(
          (checkedBox.border! as Border).top.color,
          AsodyaColors.darkTokens.brandGreen.withValues(alpha: 0.45),
        );
        expect(
          (uncheckedBox.border! as Border).top.color,
          AsodyaColors.darkTokens.border,
        );

        // Checking Terms of Service too enables Continue.
        await tester.tap(find.byKey(AsodyaNativeOnboarding.termsCheckboxKey));
        await tester.pumpAndSettle();
        expect(continueButton().onPressed, isNotNull);

        // Submit legal acceptance.
        await tester.tap(find.byKey(AsodyaNativeOnboarding.continueButtonKey));
        await tester.pumpAndSettle();

        expect(continued, isTrue);
        expect(acceptedConsent, isNotNull);
        expect(acceptedConsent!.anonAcknowledged, isTrue);
        expect(acceptedConsent!.termsOfService, isTrue);
        expect(acceptedConsent!.privacyPolicy, isTrue);
        expect(acceptedConsent!.synced, isFalse);

        // Verify post-login sync automatically posts both documents and sets synced: true.
        final AsodyaLegalSyncResult syncResult =
            await consentService.syncAfterSignIn();
        expect(syncResult.synced, isTrue);
        expect(
          postedDocs,
          <String>['terms_of_service', 'privacy_policy'],
        );
        expect((await consentService.readLocalConsent())?.synced, isTrue);
      },
    );

    testWidgets(
      'Skip jumps straight to mandatory legal gate and enforces 560px desktop form bound',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.light(minimal3dMode: true),
            home: AsodyaNativeOnboarding(
              app: AsodyaAppId.annotations,
              version: '0.6.0',
              deployedAt: DateTime.parse('2026-12-26T18:00:00+07:00'),
              onContinue: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        // AS3.RULE.01: bounded to 560px on wide desktop windows.
        final Size containerSize =
            tester.getSize(find.byKey(AsodyaNativeOnboarding.containerKey));
        expect(containerSize.width, lessThanOrEqualTo(AsodyaSpacing.formMaxWidth));

        // Rule 29 version label rendered cleanly.
        expect(
          find.text('v0.6.0 \u00B7 2026-12-26 18:00:00 ICT'),
          findsOneWidget,
        );

        // Skipping intro steps lands strictly on the non-skippable legal gate.
        await tester.tap(find.byKey(AsodyaNativeOnboarding.skipButtonKey));
        await tester.pumpAndSettle();

        expect(find.byKey(AsodyaNativeOnboarding.legalStepKey), findsOneWidget);
        expect(find.byKey(AsodyaNativeOnboarding.skipButtonKey), findsNothing);
        final AsodyaButton continueButton = tester.widget<AsodyaButton>(
          find.byKey(AsodyaNativeOnboarding.continueButtonKey),
        );
        expect(continueButton.onPressed, isNull);

        // Back button returns cleanly from legal gate to the final info step.
        await tester.tap(find.byKey(AsodyaNativeOnboarding.backButtonKey));
        await tester.pumpAndSettle();
        expect(find.text('Stay private and in control'), findsOneWidget);
        expect(
          find.byKey(AsodyaNativeOnboarding.skipButtonKey),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'retains danger accent stripe strictly on actual legal consent save errors',
      (WidgetTester tester) async {
        final LegalConsentService failingService = LegalConsentService(
          adapter: LegalConsentAdapter(store: _FailingKeyValueStore()),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AsodyaTheme.dark(),
            home: AsodyaNativeOnboarding(
              app: AsodyaAppId.tasks,
              legalConsentService: failingService,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(AsodyaNativeOnboarding.skipButtonKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AsodyaNativeOnboarding.privacyCheckboxKey));
        await tester.tap(find.byKey(AsodyaNativeOnboarding.termsCheckboxKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AsodyaNativeOnboarding.continueButtonKey));
        await tester.pumpAndSettle();

        expect(
          find.text('Could not save your legal consent locally. Try again.'),
          findsOneWidget,
        );
        expect(find.byKey(AsodyaBadge.accentStripeKey), findsOneWidget);
        final AsodyaBadge errorBadge = tester.widget<AsodyaBadge>(
          find.byType(AsodyaBadge),
        );
        expect(errorBadge.tone, AsodyaBadgeTone.danger);
        expect(errorBadge.accentEdge, AsodyaAccentEdge.left);
      },
    );
  });
}
