# Secretly: summary for FUTO

Secretly is an end-to-end encrypted messenger for Android, iOS, macOS and
Windows. It does not ask for a phone number or an email address. An account is
a key pair that the app creates on the device. The client is written in Flutter
and Dart, and the relay and key servers are written in Rust. All of it is open
source under AGPL-3.0.

## Where we are

Counted on our own servers on 4 December 2026 with the queries in
[METRICS_METHOD.md](METRICS_METHOD.md).

| | 27 September 2026 | 4 December 2026 |
|---|---|---|
| Profiles | 7,732 | 18,102 |
| Devices active in the last 24 hours | 842 | 1,474 |
| Devices active in the last 30 days | 2,982 | 6,358 |
| Group rooms | not counted | 2,769 |

A profile is not a person and a device is not a user. One person with a phone
and a laptop counts as two devices.

The current release is 1.9.4, build 1032 on phones (1.9.3, build 946, went
out on 7 December 2026), and 1.9.2, build 830 on desktop. 1.9.4 closes leaks of
the duress profile and stops the app from sending names in message metadata;
see [CHANGELOG.md](CHANGELOG.md).

We use no analytics or ad SDKs, so these server counts are the only figures we
have. Store revenue since launch is under $250. All services run on one server,
and its disk is 74% full.

## Security in short

- Messages use the Double Ratchet with an X3DH style handshake, X25519 and
  Ed25519 keys, and XChaCha20-Poly1305.
- Message length is padded to fixed sizes before encryption.
- The relay holds encrypted messages only until they are delivered, by default
  for at most 7 days. The server keeps no message history.
- Photos and videos lose their metadata on the device before they are sent.
- The local database is encrypted: SQLCipher on phones, SQLite3 Multiple
  Ciphers on desktop.
- New group calls are end-to-end encrypted with per-sender frame keys on our
  own LiveKit server.

The design follows well known protocols, but the implementation is our own and
has not had an independent audit yet. What the servers can still see is
described in [docs/THREAT_MODEL.md](docs/THREAT_MODEL.md), and what we know is
unfinished is listed in [KNOWN_ISSUES.md](KNOWN_ISSUES.md).

## What still depends on Google

| Google component | What it does in Secretly |
|---|---|
| Firebase Cloud Messaging | Android notifications. Without Google Play Services, messages arrive only while the app is open. |
| ML Kit translation and language detection | Translating messages |
| ML Kit subject segmentation | Cutting a person or object out of a photo to make a sticker |
| Play in-app update library | Update prompt on Android |

## Plan for 90 days, $5,000

| Work | USD | Done when |
|---|---|---|
| UnifiedPush support | 1,800 | A message reaches a phone without Google Play Services through a self-hosted ntfy server, and delivery time is measured before and after. |
| On-device translation with Mozilla Bergamot, desktop first | 1,400 | The agreed language pairs translate offline. Quality, speed and memory results are published, including the ones that are not good. |
| Android build without Google | 900 | Anyone can build the APK from a public tag by following the written steps, with no Firebase, ML Kit or Play libraries inside. Features that have no open replacement yet are turned off in this build. The F-Droid submission is filed. |
| Server costs for one year | 600 | The service keeps running while it grows. |
| Public report | 300 | The report is in this repository on day 90. |

Every change is either opt-in or limited to the separate Android build.
Existing installs and older versions keep working as they do now.

## Other open work

- [Review of end-to-end encryption in LiveKit](docs/audit/LIVEKIT_E2EE_REVIEW_EN.md),
  CC BY 4.0. It shows where per-frame encryption can be bypassed and is written
  for other developers who use LiveKit.
- [SeyLock](https://github.com/Arkhanhel/seylock), an open Rust library for
  reaching servers under censorship, published on
  [crates.io](https://crates.io/crates/seylock).

The client has 889 test files, and CI runs the tests on every push to this
repository.

## Commitments

- The code stays open source under AGPL-3.0.
- Secretly will not be sold to a large technology company.
- We will not use a business model that makes users the product.

Both owners of Secretly SIA, Yurii Arkhanhelskyi and Yevhen Zadorozhnyi, stand
behind these commitments.

Contact: Yurii Arkhanhelskyi, lead developer, business@secretlyapp.com
