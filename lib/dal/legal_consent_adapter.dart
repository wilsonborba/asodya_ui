import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/asodya_urls.dart';
import '../domain/models/asodya_legal_consent.dart';

/// Platform-agnostic key-value persistence contract for local consent storage.
///
/// Consuming apps can wrap `shared_preferences`, `flutter_secure_storage`, or
/// their existing local adapter without adding native plugin dependencies to
/// `asodya_ui`.
abstract interface class AsodyaKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

/// Deterministic in-memory [AsodyaKeyValueStore] implementation suitable for
/// unit tests, widget tests, and ephemeral sessions.
class InMemoryAsodyaKeyValueStore implements AsodyaKeyValueStore {
  InMemoryAsodyaKeyValueStore([Map<String, String>? initialValues])
      : _values = Map<String, String>.from(
          initialValues ?? const <String, String>{},
        );

  final Map<String, String> _values;

  /// Unmodifiable view of all stored key-value entries.
  Map<String, String> get snapshot => Map<String, String>.unmodifiable(_values);

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}

/// Asynchronous provider for request headers (for example `Authorization` or
/// `Cookie`).
typedef AsodyaAsyncHeadersProvider = Future<Map<String, String>> Function();

/// Asynchronous provider for the gateway `X-CSRF-Token` header on mutating
/// requests.
typedef AsodyaAsyncTokenProvider = Future<String?> Function();

/// DAL adapter responsible for local legal-consent persistence and remote
/// communication with `domain_api` through the public gateway
/// (`/apps/domain/v1/legal/status` and `/apps/domain/v1/legal/accept`).
class LegalConsentAdapter {
  LegalConsentAdapter({
    AsodyaKeyValueStore? store,
    http.Client? httpClient,
    this.apiBaseUrl = AsodyaUrls.apiBaseUrl,
    this.headersProvider,
    this.csrfTokenProvider,
  })  : _store = store ?? InMemoryAsodyaKeyValueStore(),
        _httpClient = httpClient ?? http.Client(),
        _ownsHttpClient = httpClient == null;

  /// Canonical storage namespace shared with `domain`.
  static const String storageNamespace = 'domain.legal';

  /// Canonical anonymous acknowledgment key (`domain.legal::anon_acknowledged`).
  static const String anonAcknowledgedKey =
      '$storageNamespace::anon_acknowledged';

  /// Canonical structured pre-login consent record key storing
  /// `{terms_of_service, privacy_policy, synced, anon_acknowledged, accepted_at}`.
  static const String consentRecordKey = '$storageNamespace::consent_record';

  final AsodyaKeyValueStore _store;
  final http.Client _httpClient;
  final bool _ownsHttpClient;

  /// Public API gateway base URL. Defaults to `https://api.asodya.com`.
  final String apiBaseUrl;

  /// Optional provider supplying authentication headers per request.
  final AsodyaAsyncHeadersProvider? headersProvider;

  /// Optional provider supplying the `X-CSRF-Token` header on POST requests.
  final AsodyaAsyncTokenProvider? csrfTokenProvider;

  /// Reads the local legal consent state from [AsodyaKeyValueStore].
  Future<AsodyaLocalLegalConsent?> readLocalConsent() async {
    final String? rawRecord = await _store.read(consentRecordKey);
    final String? rawAnon = await _store.read(anonAcknowledgedKey);
    final bool anonFlag = rawAnon == 'true';

    if (rawRecord != null && rawRecord.trim().isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(rawRecord);
        if (decoded is Map<String, dynamic>) {
          final AsodyaLocalLegalConsent parsed =
              AsodyaLocalLegalConsent.fromJson(decoded);
          return parsed.copyWith(
            anonAcknowledged: parsed.anonAcknowledged || anonFlag,
          );
        }
      } on FormatException {
        // Ignore corrupted local payload and fall back to anon flag below.
      }
    }

    if (anonFlag) {
      return const AsodyaLocalLegalConsent(
        anonAcknowledged: true,
        termsOfService: false,
        privacyPolicy: false,
        synced: false,
      );
    }
    return null;
  }

  /// Writes [consent] to both [anonAcknowledgedKey] and [consentRecordKey].
  Future<void> writeLocalConsent(AsodyaLocalLegalConsent consent) async {
    await _store.write(
      anonAcknowledgedKey,
      consent.anonAcknowledged ? 'true' : 'false',
    );
    await _store.write(
      consentRecordKey,
      jsonEncode(consent.toJson()),
    );
  }

  /// Removes all local legal consent entries.
  Future<void> clearLocalConsent() async {
    await _store.remove(anonAcknowledgedKey);
    await _store.remove(consentRecordKey);
  }

  /// Fetches authenticated per-document acceptance status from
  /// `GET /apps/domain/v1/legal/status`.
  Future<Map<String, AsodyaLegalDocumentStatus>> fetchRemoteStatus({
    Map<String, String>? headers,
  }) async {
    final Uri uri = AsodyaUrls.legalStatusUri(baseUrl: apiBaseUrl);
    final Map<String, String> resolvedHeaders = await _buildHeaders(
      extraHeaders: headers,
      includeCsrf: false,
    );

    final http.Response response = await _httpClient.get(
      uri,
      headers: resolvedHeaders,
    );
    final Map<String, dynamic> decoded = _parseResponse(response);
    final Object? rawData = decoded['data'];
    if (rawData is! Map<String, dynamic>) {
      return <String, AsodyaLegalDocumentStatus>{};
    }

    final Map<String, AsodyaLegalDocumentStatus> statuses =
        <String, AsodyaLegalDocumentStatus>{};
    for (final MapEntry<String, dynamic> entry in rawData.entries) {
      if (entry.value is Map<String, dynamic>) {
        statuses[entry.key] = AsodyaLegalDocumentStatus.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }
    return statuses;
  }

  /// Accepts one canonical legal document (`terms_of_service` or
  /// `privacy_policy`) via `POST /apps/domain/v1/legal/accept`.
  Future<AsodyaLegalDocumentStatus> acceptRemoteDocument(
    String documentType, {
    Map<String, String>? headers,
  }) async {
    if (!AsodyaLegalDocumentType.isSupported(documentType)) {
      throw ArgumentError.value(
        documentType,
        'documentType',
        'Supported legal document types are terms_of_service and privacy_policy.',
      );
    }

    final Uri uri = AsodyaUrls.legalAcceptUri(baseUrl: apiBaseUrl);
    final Map<String, String> resolvedHeaders = await _buildHeaders(
      extraHeaders: headers,
      includeCsrf: true,
    );

    final http.Response response = await _httpClient.post(
      uri,
      headers: resolvedHeaders,
      body: jsonEncode(<String, String>{'document_type': documentType}),
    );
    final Map<String, dynamic> decoded = _parseResponse(response);
    final Object? rawData = decoded['data'];
    if (rawData is Map<String, dynamic>) {
      return AsodyaLegalDocumentStatus.fromJson(rawData);
    }
    return const AsodyaLegalDocumentStatus(accepted: true);
  }

  /// Releases the internal HTTP client when created by this adapter.
  void close() {
    if (_ownsHttpClient) {
      _httpClient.close();
    }
  }

  Future<Map<String, String>> _buildHeaders({
    Map<String, String>? extraHeaders,
    required bool includeCsrf,
  }) async {
    final Map<String, String> merged = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (headersProvider != null) {
      merged.addAll(await headersProvider!());
    }
    if (includeCsrf && csrfTokenProvider != null) {
      final String? token = await csrfTokenProvider!();
      if (token != null && token.trim().isNotEmpty) {
        merged['X-CSRF-Token'] = token.trim();
      }
    }
    if (extraHeaders != null) {
      merged.addAll(extraHeaders);
    }
    return merged;
  }

  Map<String, dynamic> _parseResponse(http.Response response) {
    Map<String, dynamic> decoded = <String, dynamic>{};
    if (response.body.trim().isNotEmpty) {
      try {
        final Object? parsed = jsonDecode(response.body);
        if (parsed is Map<String, dynamic>) {
          decoded = parsed;
        }
      } on FormatException {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          throw AsodyaLegalConsentException(
            code: 'invalid_json',
            message: 'Legal API returned an invalid JSON response.',
            statusCode: response.statusCode,
          );
        }
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final Object? rawMessage = decoded['message'];
      String code = 'http_${response.statusCode}';
      String text = 'Legal consent request failed.';
      Map<String, dynamic>? details;

      if (rawMessage is Map<String, dynamic>) {
        if (rawMessage['code'] is String &&
            (rawMessage['code'] as String).isNotEmpty) {
          code = rawMessage['code'] as String;
        }
        if (rawMessage['text'] is String &&
            (rawMessage['text'] as String).isNotEmpty) {
          text = rawMessage['text'] as String;
        }
        if (rawMessage['details'] is Map<String, dynamic>) {
          details = rawMessage['details'] as Map<String, dynamic>;
        }
      } else if (rawMessage is String && rawMessage.isNotEmpty) {
        text = rawMessage;
      } else if (decoded['detail'] is String &&
          (decoded['detail'] as String).isNotEmpty) {
        text = decoded['detail'] as String;
      }

      throw AsodyaLegalConsentException(
        code: code,
        message: text,
        statusCode: response.statusCode,
        details: details,
      );
    }

    return decoded;
  }
}
