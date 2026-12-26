import '../../dal/legal_consent_adapter.dart';
import '../models/asodya_legal_consent.dart';

/// Domain service managing pre-login native legal consent persistence and
/// post-login synchronization with `domain_api` (`AS3.NATIVE.01`).
///
/// Pre-login acceptance is saved locally with `synced: false`. After sign-in,
/// [syncAfterSignIn] queries `GET /apps/domain/v1/legal/status`, posts any
/// locally accepted documents not yet recorded remotely via
/// `POST /apps/domain/v1/legal/accept`, and marks local storage `synced: true`.
class LegalConsentService {
  LegalConsentService({
    LegalConsentAdapter? adapter,
  }) : _adapter = adapter ?? LegalConsentAdapter();

  final LegalConsentAdapter _adapter;

  /// Reads the stored local legal consent record, if any.
  Future<AsodyaLocalLegalConsent?> readLocalConsent() {
    return _adapter.readLocalConsent();
  }

  /// Returns `true` when both Terms of Service and Privacy Policy have been
  /// accepted locally on this device.
  Future<bool> hasLocalAcceptance() async {
    final AsodyaLocalLegalConsent? local = await _adapter.readLocalConsent();
    return local != null && local.isComplete;
  }

  /// Persists pre-login acceptance locally with `synced: false` so it can be
  /// synchronized automatically right after sign-in.
  Future<AsodyaLocalLegalConsent> recordPreLoginAcceptance({
    bool termsOfService = true,
    bool privacyPolicy = true,
    DateTime? acceptedAt,
  }) async {
    final bool complete = termsOfService && privacyPolicy;
    final AsodyaLocalLegalConsent consent = AsodyaLocalLegalConsent(
      anonAcknowledged: complete,
      termsOfService: termsOfService,
      privacyPolicy: privacyPolicy,
      synced: false,
      acceptedAt: (acceptedAt ?? DateTime.now()).toUtc(),
    );
    await _adapter.writeLocalConsent(consent);
    return consent;
  }

  /// Synchronizes pre-login local acceptance with `domain_api` right after
  /// sign-in.
  ///
  /// Flow:
  /// 1. Reads local consent state.
  /// 2. Calls `GET /apps/domain/v1/legal/status`.
  /// 3. For each required document (`terms_of_service`, `privacy_policy`)
  ///    accepted locally with `synced == false` and not yet accepted remotely,
  ///    calls `POST /apps/domain/v1/legal/accept`.
  /// 4. Marks local consent `synced: true` when all required documents are
  ///    accepted on the backend.
  Future<AsodyaLegalSyncResult> syncAfterSignIn({
    Map<String, String>? headers,
  }) async {
    final AsodyaLocalLegalConsent? local = await _adapter.readLocalConsent();
    final Map<String, AsodyaLegalDocumentStatus> remoteStatus =
        Map<String, AsodyaLegalDocumentStatus>.from(
      await _adapter.fetchRemoteStatus(headers: headers),
    );

    final List<String> syncedDocuments = <String>[];

    if (local != null && !local.synced) {
      for (final String documentType
          in AsodyaLegalDocumentType.requiredDocuments) {
        final bool acceptedLocally = local.isDocumentAccepted(documentType);
        final bool acceptedRemotely =
            remoteStatus[documentType]?.accepted == true;
        if (acceptedLocally && !acceptedRemotely) {
          final AsodyaLegalDocumentStatus updated =
              await _adapter.acceptRemoteDocument(
            documentType,
            headers: headers,
          );
          remoteStatus[documentType] = updated;
          syncedDocuments.add(documentType);
        }
      }
    }

    final List<String> pendingDocuments = <String>[
      for (final String documentType
          in AsodyaLegalDocumentType.requiredDocuments)
        if (remoteStatus[documentType]?.accepted != true) documentType,
    ];

    if (pendingDocuments.isEmpty) {
      final AsodyaLocalLegalConsent updatedLocal = AsodyaLocalLegalConsent(
        anonAcknowledged: true,
        termsOfService: true,
        privacyPolicy: true,
        synced: true,
        acceptedAt: local?.acceptedAt ?? DateTime.now().toUtc(),
      );
      await _adapter.writeLocalConsent(updatedLocal);
      return AsodyaLegalSyncResult(
        synced: true,
        wasAlreadySynced: syncedDocuments.isEmpty,
        needsUserAcceptance: false,
        syncedDocuments: List<String>.unmodifiable(syncedDocuments),
        pendingDocuments: const <String>[],
        remoteStatus:
            Map<String, AsodyaLegalDocumentStatus>.unmodifiable(remoteStatus),
        localConsent: updatedLocal,
      );
    }

    return AsodyaLegalSyncResult(
      synced: false,
      wasAlreadySynced: false,
      needsUserAcceptance: true,
      syncedDocuments: List<String>.unmodifiable(syncedDocuments),
      pendingDocuments: List<String>.unmodifiable(pendingDocuments),
      remoteStatus:
          Map<String, AsodyaLegalDocumentStatus>.unmodifiable(remoteStatus),
      localConsent: local,
    );
  }

  /// Records acceptance of one legal document directly for an authenticated
  /// user and updates local consent state.
  Future<AsodyaLegalDocumentStatus> acceptDocument(
    String documentType, {
    Map<String, String>? headers,
  }) async {
    final AsodyaLegalDocumentStatus status =
        await _adapter.acceptRemoteDocument(
      documentType,
      headers: headers,
    );
    final AsodyaLocalLegalConsent? existing = await _adapter.readLocalConsent();
    final bool terms =
        documentType == AsodyaLegalDocumentType.termsOfService
            ? status.accepted
            : (existing?.termsOfService ?? false);
    final bool privacy =
        documentType == AsodyaLegalDocumentType.privacyPolicy
            ? status.accepted
            : (existing?.privacyPolicy ?? false);
    final bool complete = terms && privacy;
    await _adapter.writeLocalConsent(
      AsodyaLocalLegalConsent(
        anonAcknowledged: complete || (existing?.anonAcknowledged ?? false),
        termsOfService: terms,
        privacyPolicy: privacy,
        synced: complete,
        acceptedAt: status.acceptedAt ?? existing?.acceptedAt ?? DateTime.now().toUtc(),
      ),
    );
    return status;
  }

  /// Clears stored local consent flags.
  Future<void> clearLocalConsent() => _adapter.clearLocalConsent();

  /// Releases underlying adapter resources.
  void dispose() => _adapter.close();
}
