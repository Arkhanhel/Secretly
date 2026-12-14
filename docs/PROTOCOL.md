# Secretly protocol specification (as implemented)

Status: descriptive specification of the code on `main`, 12 December 2026,
re-checked on 13 December 2026 against release 1.9.4 (build 1032). It describes
what the code **does**, including weaknesses.
Where this document and the code disagree, the code wins and this document has
a bug.

Key constants were checked against the source. Production flag values come
from the public signed `/v1/config` of `keys.secretlyapp.com` read on
12 December 2026.

Companion documents: [THREAT_MODEL.md](THREAT_MODEL.md) (what we claim and do
not claim), [SECURITY_MODEL.md](SECURITY_MODEL.md) (engineering notes).

Paths: `A/` = `apps/flutter/secretly_app/lib/`, `S/` = `server/`.

---

## 1. Components and identifiers

| Component | Role |
|---|---|
| Client | Flutter app (Android, iOS, macOS, Windows). All message cryptography runs on the client. |
| Keys server (`S/keys`) | Profiles, device registration, prekey bundles, signed configuration. |
| Relay (`S/relay`) | Store-and-forward of opaque per-device envelopes, rooms metadata, push, blobs, call signalling. |
| Blob store (relay) | Encrypted attachments. |
| LiveKit SFU | Group call media. |

- **Profile** (`profile_id`): an account. Created anonymously; no phone number
  or e-mail. The client holds a 32-byte `profile_secret`; the server stores its
  SHA-256.
- **Device** (`device_id`): one installation. Each device has its own identity
  key and its own sessions.
- A profile has one or more devices (phone, desktop companions).

## 2. Cryptographic primitives

| Primitive | Use | Implementation in release builds |
|---|---|---|
| Ed25519 | device identity, request signatures, handshake signature, room message signature, account key, config signature | Dart package `cryptography` 2.9.0 (client); `ed25519-dalek` `verify_strict` (servers) |
| X25519 | prekeys, ratchet | `cryptography` 2.9.0 |
| HKDF-HMAC-SHA256, 32-byte output | all KDFs | `cryptography` 2.9.0 |
| XChaCha20-Poly1305 | messages, room messages, attachments, local content | `cryptography` 2.9.0; Rust `chacha20poly1305` 0.10 for local at-rest content on Android and Windows only |
| AES-GCM | group call frames (LiveKit frame cryptor) | flutter_webrtc native |
| PBKDF2-HMAC-SHA256 | app PIN (200 000 iterations), backups (400 000 / 200 000) | `cryptography` |
| SHA-256 | fingerprints, hashes | `crypto` 3.0.7 |

Randomness: `Random.secure()` (Dart), `OsRng` (Rust). Message cryptography is
pure Dart in every build.

## 3. Registration (keys server)

1. `POST /v1/profile/create` (unauthenticated) → `profile_id`,
   `profile_secret_b64` (32 bytes).
2. Device keys (`A/security/device_keys.dart`):
   - identity key IK: Ed25519 from a 32-byte seed kept in the OS keychain/keystore;
   - signed prekey SPK: X25519; `spk_sig = Ed25519(IK, SPK_pub)` — raw 32 bytes,
     **no context string**;
   - one-time prekeys OTK: X25519, `{prekey_id, prekey_pub_b64}`.
3. `GET /v1/device/challenge` → 32-byte nonce, 2-minute TTL, one use.
4. `POST /v1/device/register_proof`: Ed25519 over
   ```
   SECRETLY-DEVICE-REGISTER-V1\nprofile_id=…\ndevice_id=…\nidentity_key_pub_b64=…\nts_ms=…\nnonce_b64=…\n
   ```
   plus the profile secret. Binds `device_id` to IK.
5. `POST /v1/keys/publish` (signed `SECRETLY-KEYS-PUBLISH-V1`): IK, SPK,
   `spk_sig`, OTKs (≤ 200 per call; the signature covers
   SHA-256 over `id(u64 BE) ‖ pub_b64 ‖ "\n"` sorted by id). Optional
   `account_identity_pub_b64` + `device_cert_b64` (see §9).
6. Bundle fetch, device lists and nickname search require a signed request by
   default.

Production state: SPK rotation is off (`spk_rotate_share = 0`, `spk_id` = 1);
OTK private halves are only marked used, not erased (`otk_hygiene_share = 0`).

## 4. Request authentication

Every relay and keys request is signed with the device IK (Ed25519) over a
canonical text:

```
<DOMAIN-TAG>\nkey=value\n…ts_ms=<ms>\nnonce_b64=<16 random bytes, base64>\n
```

Headers: `x-secretly-device-id`, `x-secretly-ts-ms`, `x-secretly-nonce-b64`,
`x-secretly-signature-b64`. Servers accept |ts − now| ≤ 5 min and reject a
repeated `device:nonce` within 10 minutes (cache persisted to disk every 2 s).
Domain tags are listed in `A/security/auth_signer.dart`.

Exceptions: `SECRETLY-PROFILE-META-SET-V1` carries no timestamp or nonce (the
profile secret is also required). WebSocket: one signed `HelloAuth`
(`SECRETLY-RELAY-HELLO-V1`), later frames are bound to the authenticated
socket, not signed individually.

## 5. One-to-one session setup

Initiator A, recipient device D (`A/ratchet/session_v1.dart`,
`A/ratchet/session_manager_v3.dart`):

1. Fetch D's bundle from the keys server. Verify `spk_sig` with the bundle's
   IK. Pin D's IK on first use (TOFU, `contactDeviceUpsert`).
2. Ephemeral X25519 key `eph`.
3. `DH1 = X25519(eph, SPK_D)`; if an OTK was handed out,
   `DH2 = X25519(eph, OTK_D)`.
4. `root = HKDF(ikm = DH1 ‖ DH2?, salt = ∅, info = "secretly/root/v1")`.
5. Double Ratchet init: A's first ratchet key is `eph`;
   `(RK, CKs) = KDF_RK(root, X25519(eph, SPK_D))`. D's first ratchet key is
   SPK_D.

**Neither identity key takes part in the key agreement.** The root does not
authenticate the initiator. Initiator authentication rests on:

- **Handshake signature** `hs_sig` (Ed25519 by A's IK, header field
  `hs_sig_b64`) over
  ```
  "secretly-hs-sig-v1" 0x00 ‖ lp(sender_device_id) ‖ lp(recipient_device_id)
  ‖ lp(eph_pub) ‖ lp(recipient_SPK_pub) ‖ u32be(spk_id) ‖ u8(has_otk) ‖ u32be(otk_id|0)
  ```
  (`lp` = u16 BE length ‖ bytes; `A/ratchet/handshake_signature.dart`).
- **`hsv: 1`** in every ordinary header of a signing device (inside the AAD).
- Rejection of an unsigned or wrongly signed handshake happens **only** for a
  sender that has already proven it signs, or if `hs_auth.require_all` is on
  (production: off). Otherwise unsigned handshakes are accepted and counted.
- **Relay sender stamp** (C-1): the relay attaches the authenticated
  `from_device_id`; the client drops a wire whose header names another device
  or itself.

## 6. Double Ratchet (v3)

`A/ratchet/double_ratchet_v3.dart`:

- `KDF_RK(RK, dh_out)`: `RK' = HKDF(ikm = dh_out, salt = RK, info = "secretly/dr/rk/v1/rk")`,
  `CK = HKDF(ikm = dh_out, salt = RK, info = "secretly/dr/rk/v1/ck")`.
- `KDF_CK(CK)`: `CK' = HKDF(ikm = CK, salt = ∅, info = "secretly/dr/ck_step/v1")`,
  `MK = HKDF(ikm = CK, salt = ∅, info = "secretly/dr/mk/v1/<n>")`, `<n>` = decimal
  message index.
- AEAD: XChaCha20-Poly1305, **random** 24-byte nonce per message;
  ciphertext = `nonce(24) ‖ ct ‖ tag(16)`.
- AAD = the exact UTF-8 header bytes as transmitted (non-canonical JSON; the
  receiver uses the received bytes, never re-serialises).
- Headers are **not encrypted**: sender device id, ratchet public key, `pn`,
  `n`, session creation time `se` are visible to the relay.
- Skipped message keys: 200 per skip loop on phones; desktop up to 5 000
  (server-tunable to 25 000, storage capped at 2 000 per peer); pruned after
  7 days. Up to 8 archived sessions tried as fallback.
- Simultaneous session start (glare): within 360 s the session whose root key
  (base64) sorts lower wins.

## 7. Wire format

Common envelope:
```
magic(4) ‖ kind(u8: 0 session, 1 prekey) ‖ header_len(u16 BE) ‖ header JSON (UTF-8) ‖ ciphertext
```

| Magic | Name | Sent | Accepted on receive |
|---|---|---|---|
| `SKS2` (53 4B 53 32) | RatchetWireV3 | yes (only format sent) | yes |
| `SKS1` (53 4B 53 31) | legacy v1, symmetric chain, no AAD, no DH ratchet | no (no build since February 2026) | yes, without handshake signature check — **unless** the device falls inside `prekeys.legacy_wire_reject_share` of the signed config; then it is dropped before decryption and acknowledged (from the next release; share is 0 until then) |
| `SKR1` | room raw broadcast (§10) | rooms | yes, signed only |

Headers:
- session: `sender_device_id, dh_pub_b64, pn, n[, se][, hsv]`;
- prekey: `sender_device_id, sender_eph_pub_b64, spk_id[, otk_id][, hs_sig_b64], dh_pub_b64, pn, n, se`.

Receive order: drop self-addressed → drop sender-stamp mismatch → try SKS2 →
SKS1 → local content-key fallback (a wire sealed with the device's own at-rest
key).

## 8. Payload layer

Plaintext = JSON `E2ePayloadV1` (`A/models/e2e_payload_v1.dart`):
`{v:1, sender_device_id, created_at_ms, events:[…], caps?}`.

Events: `msg` (text, reply, mentions, topic, link preview, `exp`), `sys`,
`rcpt` (`delivered` | `read` | `nack_undecryptable`), `att`, `sticker`, `call`,
`gkey`, `gmsg`, `gkeyreq`, `gkeyack`. Capabilities: `rk2`, `rc1`, `msx1`.

Control messages are `msg` texts with a `__secretly_…` prefix, hidden in the
UI: delete-for-all, edit, QR pairing, conversation timer, session revoke, call
keys.

**Padding:** JSON payloads are padded with spaces to 160 / 512 / 1024 / 2048 /
4096 bytes, then multiples of 4096 (`A/ratchet/payload_padding.dart`). Gated
by `privacy.pad_send_share` — **100 % in production** (12.12.2026).

**Disappearing messages:** `exp` 1 s – 1 year; enforced by a local sweep on
each device. Not cryptographic: a modified client can keep messages.

**Receipts:** `delivered` is sent only after decrypt and apply succeed, so the
relay cannot forge it.

## 9. Multi-device

- One pairwise Double Ratchet session per peer **device**; the sender encrypts
  once per target device.
- Target device list: keys-server bundle/statuses cached locally; the relay's
  active-device list can only narrow it.
- The sender's own other devices receive copies through their own pairwise
  sessions (hidden control texts).
- Device-to-profile binding **trusts the keys server**. Account-key
  certificates (`"secretly-device-cert-v1|profileId|deviceId|IK_b64"`, signed
  by a per-profile Ed25519 account key) are published and counted but **not
  enforced**.
- A new device of a known contact triggers a visible notice; a changed IK
  clears verification and resets the session.

**Safety number** shown to users: per device,
`SHA-256(IK_pub)` first 96 bits, as `xxxxxx-xxxxxx-xxxxxx-xxxxxx`. A two-party
account-key number is defined in code but unused.

## 10. Rooms (groups)

Per-sender chains ("sender keys", `A/ratchet/room_key_*.dart`):

- Generation: `epoch+1`, chain key = 32 random bytes, counter 0, fresh Ed25519
  signing seed.
- Step: `MK = HKDF(CK, salt = roomId, info = "secretly/room/msg/v1")`,
  `CK' = HKDF(CK, salt = roomId, info = "secretly/room/chain/v1")`; old link
  dropped; max skip 200; replays refused.
- AEAD: XChaCha20-Poly1305, random nonce; AAD = `"roomId|senderDeviceId|epoch|counter"`.
- Signature (K-1): Ed25519 by the generation's signing key over
  `"secretly/room/sig/v1" ‖ lp32(AAD) ‖ lp32(nonce) ‖ lp32(ct‖tag)`. A generation
  announced with a signing key rejects unsigned or bad messages.
- Distribution: `gkey {room_id, epoch, counter, chain_key_b64, signing_pub_b64}`
  over the pairwise E2EE channel to each member device (and own devices) that
  advertises `rk2`. The current chain position is sent, never counter 0, so a
  late joiner cannot read earlier messages. A generation is used only after
  every member device acknowledged it (`gkeyack`); until then pairwise fan-out.
- Rotation: device-set change, 7 days, 2 000 messages, missing signing seed.
- Transport: `gmsg` inside per-device pairwise envelopes, or **raw broadcast**
  (`SKR1`, signed `gmsg` sent once, relay fans out to ≤ 400 members that
  acknowledged `raw_v1`). Production: sender keys on, raw broadcast on, rooms up
  to 50 members for builds ≥ 600 (12.12.2026).
- **Room metadata on the relay is plaintext**: title, description, avatar,
  members and roles, invite links.

## 11. Attachments

- Per attachment: random 32-byte `file_key`, XChaCha20-Poly1305; random
  32-byte blob access token.
- Chunked format `SATT1`: header `"SATT1" ‖ 0x01 ‖ chunk_size(u32 BE, default
  65 536) ‖ nonce_prefix(16)`; per chunk `plain_len(u32 BE) ‖ tag(16) ‖ ct`;
  nonce = `nonce_prefix ‖ u64be(counter)`. **No AAD and no final-chunk marker**;
  truncation is detected only by comparing with the size in the `att` event.
- `file_key_b64`, access token and size travel inside the E2EE `att` event.
- Server sees: ciphertext, size, TTL, SHA-256 of the access token, uploader
  device.

## 12. Calls

- **One-to-one:** WebRTC, DTLS-SRTP end to end; signalling inside the E2EE
  channel; TURN relays media without decrypting it.
- **Group calls:** LiveKit SFU with per-sender frame keys (AES-GCM frame
  cryptor, key ring 16). Keys: 32 random bytes per sender, sent to each
  participant device as an E2EE control message
  (`__secretly_room_call_key_v1__`, TTL 90 s) after checks (room membership,
  call snapshot, epoch monotonic, clock skew ±10 min, rate limit). Rotation on
  leave, on transport loss after 15 s, on reconnect; **not on join** (the
  newcomer gets the current key). Production: E2EE for 100 % of new group
  calls, not required (an older client can start a non-E2EE call), up to 20
  participants.

## 13. Relay: storage, metadata, push

Per queued message (`pending`): recipient device, seq, msg_id, ciphertext,
`transport_meta_json`, expiry, `from_device_id`. TTL ≤ 7 days (control 1 h),
≤ 5 000 pending per device, deleted on ack or expiry. Ciphertext ≤ 256 KiB.

**Sealed sender: no.** The relay knows sender and recipient devices (and so
profiles), size, time and IP.

`transport_meta_json` is **plaintext to the relay**. It exists so the relay
can build push notifications. Fields: `convo_id, is_group, category,
message_kind, payload_event_id, created_at_ms, sender_profile_id, silent`.

- Message text is not included (since 24.09.2026).
- `sender_display_name` and `convo_title`: older builds still send them; the
  relay drops them before storing (since 12.12.2026, rows queued earlier are
  scrubbed on start) and the client stops sending them from the next release.
  The relay never used them for push: it takes the sender's nickname from its
  own profile data and the room title from its own room table.
- The relay therefore still **knows** nicknames (public, used for search) and
  room titles and members (§10).

Push (FCM / APNs; VoIP via APNs): data `type, device_id, sender_device_id,
msg_id, wake_kind`, and for chats `convo_id, message_kind, is_group`,
notification title/body by the user's privacy level: 0 — "Secretly / New
message"; 1 — sender name; 2 — sender name or room title + kind. Never message
text. Google and Apple therefore see sender names at levels 1–2.

The relay also stores each device's push policy (muted conversations, quiet
hours, time zone).

## 14. Signed configuration

`GET /v1/config` returns blocks signed with Ed25519 by the configuration key
(public key compiled into release builds). Each block has its own frozen
signed string, e.g. `secretly-handshake-auth-v1|enforce_disabled|issued`.
Unverified blocks: security features fail **closed** to defaults; billing
fails **open**. Anti-rollback only on the main payload's `issued_at_ms`.
The keys server holds the signing key, so a compromised keys server can sign
configuration (for example lift handshake rejections).

## 15. Transport

TLS validated against the OS root store (Dart path) or `webpki-roots`
(SeyLock path). **No certificate pinning.** Release builds refuse plain
`http`/`ws`. SeyLock (MPL-2.0) runs as a local proxy and can reach the servers
directly, by pinned IP with the real SNI, via mirrors, CDN hosts, volunteer
proxies or SOCKS; Tor only with user consent and server flag (off). The
endpoint list is signed (`secretly-endpoints-v1\n`); in production no list is
published yet (`endpoints_version = 0`).

## 16. Local storage, PIN and duress code

- Database: SQLCipher (phones), SQLite3 Multiple Ciphers (desktop); random
  32-byte passphrase in the OS keychain/keystore. Media: regular files under OS
  storage encryption.
- App PIN and duress code: PBKDF2-HMAC-SHA256, 200 000 iterations, 16-byte
  salt, constant-time compare; both checks run on every attempt (a dummy
  record when no duress code exists). Records in secure storage under
  `secretly/app_lock_secret_v1/{app,duress}`. Biometrics open the real profile.
- Duress code opens a second, separate local profile ("alt space"): prefs
  prefix `flutter.s.alt.`, files under `spaces/alt`, secure-storage prefix
  `space/alt/`. Optional wipe of the real profile (unlink, no overwrite;
  server not contacted).
- Before the decoy registers push, the real device's push token is withdrawn
  with a signed request (`DuressPushSilencer`, A0, 12.12.2026) so the server
  no longer drops the real device from delivery. The relay sees when this
  happens.
- **Not deniable:** the duress record, the `secretly_active_space_v1` flag and
  the `spaces/alt` tree are visible to a forensic examiner. See THREAT_MODEL.

## 17. Deviations from Signal and open issues (for auditors)

| # | Issue | Where |
|---|---|---|
| P1 | No identity-key DH; initiator authentication relies on an optional handshake signature enforced only after first proof | §5 |
| P2 | `SKS1` still accepted on receive without signature check; refusal ready under a signed flag, enabled after the next release | §7 |
| P3 | Local content-key fallback on the receive path | §7 |
| P4 | Plaintext headers incl. session creation time; non-canonical JSON AAD | §6 |
| P5 | No sealed sender; the relay knows nicknames and room titles and puts them in push notifications (privacy levels 1–2) seen by Google/Apple. Redundant copies in `transport_meta_json` removed 12.12.2026 | §13 |
| P6 | SPK not rotated; used OTK private keys retained | §3 |
| P7 | SPK signature has no context string | §3 |
| P8 | Device-to-profile binding trusts the keys server; account certificates not enforced | §9 |
| P9 | Attachment chunks: no AAD, no final-chunk marker | §11 |
| P10 | Group call keys not rotated on join | §12 |
| P11 | Room metadata in plaintext on the relay | §10 |
| P12 | No certificate pinning | §15 |
| P13 | Config signing key on the keys server | §14 |
| P14 | `PROFILE-META-SET` request replayable; WebSocket frames not individually signed | §4 |
| P15 | Disappearing messages enforced locally only | §8 |
| P16 | Duress profile detectable by forensics | §16 |
| P17 | Message cryptography in pure Dart (side channels, constant-time behaviour of the library not reviewed) | §2 |

## 18. Suggested audit focus

1. §5–7: session setup, handshake signature enforcement logic, receive-path
   fallbacks (P1–P4).
2. §10: room sender keys, signatures, rotation and raw broadcast.
3. §16: PIN/duress storage and the A0 changes.
4. §11: attachment format.
