import 'package:flutter/foundation.dart';

/// Canonical legal document type identifiers matching `domain_api`
/// (`/apps/domain/v1/legal/status` and `/apps/domain/v1/legal/accept`).
abstract final class AsodyaLegalDocumentType {
  /// Asodya Terms of Service identifier.
  static const String termsOfService = 'terms_of_service';

  /// Asodya Privacy Policy identifier.
  static const String privacyPolicy = 'privacy_policy';

  /// Required legal documents accepted before entering a native app.
  static const List<String> requiredDocuments = <String>[
    termsOfService,
    privacyPolicy,
  ];

  /// Returns `true` when [documentType] is a supported canonical identifier.
  static bool isSupported(String documentType) {
    return documentType == termsOfService || documentType == privacyPolicy;
  }
}

/// Remote acceptance status for one legal document returned by `domain_api`.
@immutable
class AsodyaLegalDocumentStatus {
  const AsodyaLegalDocumentStatus({
    required this.accepted,
    this.version,
    this.acceptedAt,
    this.currentVersion,
  });

  /// Whether the authenticated user has accepted the current document version.
  final bool accepted;

  /// Version accepted by the user, or `null` if never accepted.
  final String? version;

  /// Acceptance timestamp reported by the backend, or `null`.
  final DateTime? acceptedAt;

  /// Active document version currently required by the backend.
  final String? currentVersion;

  factory AsodyaLegalDocumentStatus.fromJson(Map<String, dynamic> json) {
    final Object? rawAcceptedAt = json['accepted_at'];
    DateTime? parsedAcceptedAt;
    if (rawAcceptedAt is String && rawAcceptedAt.trim().isNotEmpty) {
      parsedAcceptedAt = DateTime.tryParse(rawAcceptedAt.trim());
    }
    return AsodyaLegalDocumentStatus(
      accepted: json['accepted'] == true,
      version: json['version'] as String?,
      acceptedAt: parsedAcceptedAt,
      currentVersion: json['current_version'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'accepted': accepted,
      'version': version,
      'accepted_at': acceptedAt?.toUtc().toIso8601String(),
      'current_version': currentVersion,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AsodyaLegalDocumentStatus &&
        other.accepted == accepted &&
        other.version == version &&
        other.acceptedAt == acceptedAt &&
        other.currentVersion == currentVersion;
  }

  @override
  int get hashCode =>
      Object.hash(accepted, version, acceptedAt, currentVersion);
}

/// Local pre-login and sync-state legal consent record (`AS3.NATIVE.01`).
///
/// Uses canonical snake_case keys matching the Asodya API contract (Rule 25).
@immutable
class AsodyaLocalLegalConsent {
  const AsodyaLocalLegalConsent({
    required this.anonAcknowledged,
    required this.termsOfService,
    required this.privacyPolicy,
    required this.synced,
    this.acceptedAt,
  });

  /// Legacy-compatible anonymous acknowledgment flag (`domain.legal::anon_acknowledged`).
  final bool anonAcknowledged;

  /// Local acceptance flag for `terms_of_service`.
  final bool termsOfService;

  /// Local acceptance flag for `privacy_policy`.
  final bool privacyPolicy;

  /// Whether local pre-login acceptance has been synced with `domain_api`.
  final bool synced;

  /// Timestamp when pre-login acceptance was recorded on-device.
  final DateTime? acceptedAt;

  /// True when both mandatory documents were accepted locally.
  bool get isComplete => termsOfService && privacyPolicy;

  /// True when local acceptance still needs to be pushed after sign-in.
  bool get needsRemoteSync => isComplete && !synced;

  /// Returns whether [documentType] has been accepted locally.
  bool isDocumentAccepted(String documentType) {
    switch (documentType) {
      case AsodyaLegalDocumentType.termsOfService:
        return termsOfService;
      case AsodyaLegalDocumentType.privacyPolicy:
        return privacyPolicy;
      default:
        return false;
    }
  }

  AsodyaLocalLegalConsent copyWith({
    bool? anonAcknowledged,
    bool? termsOfService,
    bool? privacyPolicy,
    bool? synced,
    DateTime? acceptedAt,
  }) {
    return AsodyaLocalLegalConsent(
      anonAcknowledged: anonAcknowledged ?? this.anonAcknowledged,
      termsOfService: termsOfService ?? this.termsOfService,
      privacyPolicy: privacyPolicy ?? this.privacyPolicy,
      synced: synced ?? this.synced,
      acceptedAt: acceptedAt ?? this.acceptedAt,
    );
  }

  factory AsodyaLocalLegalConsent.fromJson(Map<String, dynamic> json) {
    final Object? rawAcceptedAt = json['accepted_at'];
    DateTime? parsedAcceptedAt;
    if (rawAcceptedAt is String && rawAcceptedAt.trim().isNotEmpty) {
      parsedAcceptedAt = DateTime.tryParse(rawAcceptedAt.trim());
    }
    final bool terms = json['terms_of_service'] == true;
    final bool privacy = json['privacy_policy'] == true;
    final bool anon =
        json['anon_acknowledged'] == true || (terms && privacy);
    return AsodyaLocalLegalConsent(
      anonAcknowledged: anon,
      termsOfService: terms,
      privacyPolicy: privacy,
      synced: json['synced'] == true,
      acceptedAt: parsedAcceptedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'anon_acknowledged': anonAcknowledged,
      'terms_of_service': termsOfService,
      'privacy_policy': privacyPolicy,
      'synced': synced,
      if (acceptedAt != null)
        'accepted_at': acceptedAt!.toUtc().toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AsodyaLocalLegalConsent &&
        other.anonAcknowledged == anonAcknowledged &&
        other.termsOfService == termsOfService &&
        other.privacyPolicy == privacyPolicy &&
        other.synced == synced &&
        other.acceptedAt == acceptedAt;
  }

  @override
  int get hashCode => Object.hash(
        anonAcknowledged,
        termsOfService,
        privacyPolicy,
        synced,
        acceptedAt,
      );
}

/// Outcome of syncing pre-login consent with `domain_api` after sign-in.
@immutable
class AsodyaLegalSyncResult {
  const AsodyaLegalSyncResult({
    required this.synced,
    required this.wasAlreadySynced,
    required this.needsUserAcceptance,
    required this.syncedDocuments,
    required this.pendingDocuments,
    required this.remoteStatus,
    this.localConsent,
  });

  /// True when all required legal documents are accepted on the backend.
  final bool synced;

  /// True when the backend already had all documents accepted before sync.
  final bool wasAlreadySynced;

  /// True when the user must explicitly accept one or more documents (for
  /// example after a version bump or when no local acceptance existed).
  final bool needsUserAcceptance;

  /// Document identifiers posted to `POST /apps/domain/v1/legal/accept`
  /// during this sync run.
  final List<String> syncedDocuments;

  /// Document identifiers still unaccepted on the backend.
  final List<String> pendingDocuments;

  /// Latest per-document status map from `domain_api`.
  final Map<String, AsodyaLegalDocumentStatus> remoteStatus;

  /// Updated local consent record stored on-device, if present.
  final AsodyaLocalLegalConsent? localConsent;

  /// True when zero required documents remain pending.
  bool get isFullyAccepted => pendingDocuments.isEmpty;
}

/// Exception thrown when a legal consent API call fails.
class AsodyaLegalConsentException implements Exception {
  const AsodyaLegalConsentException({
    required this.code,
    required this.message,
    this.statusCode,
    this.details,
  });

  /// Application error code (from Rule 28 Option 2 `message.code` or fallback).
  final String code;

  /// Human-readable error explanation.
  final String message;

  /// HTTP response status code, if available.
  final int? statusCode;

  /// Optional structured error details from Rule 28 `message.details`.
  final Map<String, dynamic>? details;

  @override
  String toString() {
    final String statusPart =
        statusCode == null ? '' : ' (HTTP $statusCode)';
    return 'AsodyaLegalConsentException[$code]$statusPart: $message';
  }
}
