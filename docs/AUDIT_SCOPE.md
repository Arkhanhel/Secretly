# Secretly: proposed scope for an independent security audit

Status: draft for a request to the OTF Security Lab, 12 December 2026
(updated 13 December 2026 for release 1.9.4, build 1032).
Commit to audit: the head of `main` in the public repository at the time the
audit starts (we will tag it `audit-2027-01`).

---

## 1. What Secretly is

An end-to-end encrypted messenger (AGPL-3.0) for Android, iOS, macOS and
Windows: Flutter client, two Rust servers (keys, relay). No phone number or
e-mail; profiles are anonymous identifiers. About 2,400 active Android installs
and 3,700 iOS first downloads in 2026; a growing share of users is in
countries rated "Not Free" by Freedom House.

The cryptography is our own implementation of known constructions (X3DH-like
setup, Double Ratchet, sender keys) on standard primitives (X25519, Ed25519,
HKDF-SHA256, XChaCha20-Poly1305). It has **never been audited**. This is the
main reason for the request.

## 2. Goals of the audit

1. Find flaws that break confidentiality or authenticity of one-to-one and
   group messages against a malicious server or network.
2. Check that the implementation matches [PROTOCOL.md](PROTOCOL.md), and say
   where the specification itself is weak.
3. Review local protection of keys and data on a seized, locked or unlocked
   phone, including the duress code.
4. Give a prioritised list of fixes we can act on within weeks.

## 3. In scope

Effort estimates assume about 80 hours in total. Line counts are for the files
listed; the client controller is very large, so the relevant functions are
named.

### A. One-to-one protocol — highest priority (~35 h)

| Area | Files (`apps/flutter/secretly_app/lib/`) | Lines |
|---|---|---|
| Session setup, Double Ratchet, wire formats, padding | `ratchet/session_v1.dart`, `double_ratchet_v3.dart`, `session_manager_v3.dart`, `wire_v3.dart`, `wire_v1.dart`, `session_manager_v1.dart`, `handshake_signature.dart`, `payload_padding.dart`, `ratchet_skip_limits.dart`, `decrypt_worker.dart` | ≈ 3 900 |
| Device keys, prekeys | `security/device_keys.dart`, `messages/prekey_flags.dart` | ≈ 900 |
| Payload layer, control messages | `models/e2e_payload_v1.dart`, `app/message_command_utils.dart` | ≈ 1 100 + part |
| Receive path | `app/app_controller.dart`: `_handleDelivered` (≈ l. 56108), `_applyDecryptedInbound` (≈ l. 56966) | ≈ 900 |
| Send fan-out and device trust | `app/app_controller.dart`: `_listRecipientDevicesForSend` (≈ l. 42152), `_sendGateBlockingDevices` (≈ l. 44001), self-mirror functions (≈ l. 44726–44900); `transport/attested_senders.dart`; `security/account_identity.dart` | ≈ 1 000 |

Questions we ask specifically (numbers refer to PROTOCOL.md §17):

- **P1.** Neither identity key takes part in the key agreement; initiator
  authentication relies on a handshake signature that is enforced only after a
  device has proven it signs. How exploitable is this for a malicious keys
  server, and is the transition logic (`hs_auth`, `hsv`) sound?
- **P2/P3.** Receive-path fallbacks: legacy `SKS1` (refusal behind a signed
  flag since 12.12.2026) and the local content-key fallback.
- **P4.** Unencrypted headers; AAD is the received JSON bytes; random 24-byte
  nonces with XChaCha20.
- **P6/P7.** No SPK rotation in production; used one-time prekey private halves
  retained; SPK signature without context string.
- **P8.** Device-to-profile binding trusts the keys server; account-key
  certificates published but not enforced.
- Session reset, glare resolution, skipped-key limits, archived-session
  fallback: can an attacker force a downgrade, a replay, or decryption under an
  old session?

### B. Group messaging — high priority (~20 h)

| Area | Files | Lines |
|---|---|---|
| Sender-key chain, rotation, signatures | `ratchet/room_key_chain.dart`, `room_key_manager.dart`, `room_message_signature.dart` | ≈ 930 |
| Raw broadcast wire | `rooms/room_raw_wire.dart` | 48 |
| Key distribution and receive | `app/app_controller.dart`: `_roomRawBroadcast`, `_deliverRoomKeyTo`, `_handleRoomKeyWires`, `_maybeRequestRoomKey`, `_applyRoomSenderKeyMessage`, `_applyRawRoomWire` (≈ l. 56905–58900) | ≈ 1 200 |
| Relay fan-out checks | `server/relay/src/main.rs`: room broadcast handler (search `SECRETLY-RELAY-ROOM-BROADCAST-V1`) | ≈ 200 |

Questions: membership changes and rotation (can a removed member keep reading,
can a new member read history); forgery by a member or by the relay; replay;
the acknowledgement gate before a new generation is used.

### C. Key storage, PIN and duress code — high priority (~15 h)

| Area | Files | Lines |
|---|---|---|
| PIN / duress verification, lockout, wipe | `security/app_security_manager.dart`, `space_gate.dart`, `profile_space.dart`, `profile_space_wipe.dart`, `duress_push_silencer.dart` | ≈ 2 200 |
| Secret storage per platform | `security/secure_secrets.dart`, `serialized_secure_storage.dart`, `secure_storage_options.dart`, `keychain_migration.dart` | ≈ 1 200 |
| Backups | `security/safe_backup.dart`, `recovery_kit.dart` | ≈ 900 |
| Local content encryption | `crypto/*.dart`, `core/rust/secretly_core` | ≈ 600 |

Questions: what a forensic examiner learns from a seized phone in each state
(locked before first unlock, locked after, unlocked); whether the duress
profile can be distinguished (we already list known indicators in PROTOCOL.md
§16); timing differences between real PIN, duress code and wrong PIN; wipe
completeness.

### D. Server-side authentication — medium priority (~10 h)

| Area | Files | Lines |
|---|---|---|
| Request signing | `security/auth_signer.dart`; servers: signature verification and nonce cache in `server/relay/src/main.rs`, `server/keys/src/main.rs`, `*/nonce_persist.rs` | ≈ 1 600 |
| Device registration and bundle publishing | `server/keys/src/main.rs`: `register_proof`, `keys/publish`, bundle fetch | ≈ 800 |
| Signed configuration | `entitlements/entitlement_signature.dart`, `entitlement_repository.dart`; keys config signing | ≈ 1 500 |

Questions: replay outside the nonce cache; P14 (`PROFILE-META-SET` without
timestamp; WebSocket frames bound only to the authenticated socket); P13
(configuration signing key held by the keys server — what a compromised keys
server can switch off).

## 4. Out of scope

- UI, monetization, stickers, music, wallpapers, admin console.
- Group call media (LiveKit frame encryption, PROTOCOL.md §12) and one-to-one
  WebRTC — unless time remains; we list P10 for information.
- Transport library SeyLock (separate project, MPL-2.0), censorship
  circumvention, Tor.
- Attachments format (P9) — unless time remains.
- Server infrastructure, hosting, Caddy, backups, denial of service.
- Third-party libraries themselves (Dart `cryptography`, SQLCipher,
  flutter_webrtc), except how we use them. P17 (constant-time behaviour of the
  pure-Dart cryptography) is a question about our choice, not a library audit.
- Metadata that the design knowingly exposes (PROTOCOL.md P5, P11) — we know
  about it; advice is welcome but not required.

## 5. Threat model for the audit

- **Adversary 1: the server operator** (or anyone who controls keys and relay):
  can drop, delay, replay, reorder and inject messages; serves prekey bundles
  and device lists; signs configuration. Must not read message contents or
  impersonate a verified contact without a visible key change.
- **Adversary 2: the network**: sees and modifies traffic, may hold a
  certificate trusted by the OS (no pinning, P12).
- **Adversary 3: a person with the phone**: border or police seizure, possibly
  with forensic tools (Cellebrite class), possibly forcing the user to unlock.
- Not in the model: a compromised operating system or a malicious contact
  sharing what they legitimately received.

Details: [THREAT_MODEL.md](THREAT_MODEL.md).

## 6. What we provide

- [PROTOCOL.md](PROTOCOL.md) — protocol as implemented, with 17 known issues.
- [THREAT_MODEL.md](THREAT_MODEL.md), [SECURITY_MODEL.md](SECURITY_MODEL.md);
  internal delivery-pipeline notes on request.
- Build instructions and test suites: `flutter test`
  (`apps/flutter/secretly_app`), `cargo test --workspace` (`server/`).
- Test builds for Android and iOS (TestFlight) pointed at production, plus a written guide to run keys and relay locally for destructive tests
  (to be added before the audit starts). We will not ask auditors to test
  against other users' accounts.
- A maintainer available for questions within one working day (English or
  Russian).

## 7. Disclosure and fixes

- Findings go to the maintainer privately ([SECURITY.md](../SECURITY.md)).
- We aim to fix critical issues within 30 days and others within 90 days, and
  to publish the report with our responses after fixes are released.
- Fixes that change the protocol are shipped behind signed server flags so
  older builds keep working, as was done for P2 and P5.

## 8. Already fixed before the audit

| Date | Item |
|---|---|
| 17.09.2026 | Relay sender stamp; wires naming another sender or the device itself dropped (C-1) |
| 24.09.2026 | Message text removed from push notifications and relay storage |
| 24.09.2026 | Handshake signature (C-2) |
| 12.12.2026 | Duress code: leaks of the real profile closed (A0) |
| 12.12.2026 | Sender name and conversation title no longer stored by the relay (P5, partial) |
| 12.12.2026 | Refusal of the legacy `SKS1` wire behind a signed flag (P2) |
