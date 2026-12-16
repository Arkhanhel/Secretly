# Funding plan

This file is the long form of [`funding.json`](funding.json). The manifest
format allows 500 characters for each plan, so the breakdown is here.

Where we stand: no grants, investors or sponsors so far, and no commercial
licence sold. Store sales since launch are under 250 US dollars. Cash costs in
2026 were about 300 US dollars. They are this small only because all
development time has been unpaid. A request for 5,000 US dollars to FUTO is
pending.

All amounts are in US dollars. Maintainer time is counted at 50 dollars an
hour. Hours are estimates.

## Plan 1 — one year of servers and maintenance, 10,000

Keeps the service running and patched for twelve months.

| Part | Amount | What it is |
|---|---|---|
| Infrastructure | about 2,000 | Hosting, which costs about 600 a year today with every service on one host; a second host, so that not every service runs on one machine; store developer fees; a code-signing certificate for the Windows installer, which is unsigned today ([#8](https://github.com/Arkhanhel/Secretly/issues/8)). |
| Maintainer time | about 8,000 | 160 hours: security fixes, dependency updates and releases on four platforms. |

If the pending FUTO request is granted, the 600 dollars it includes for hosting
comes off this plan.

## Plan 2 — signed room membership and three protocol rollouts, 25,000

500 hours, in three parts. Each part is tied to entries in
[`KNOWN_ISSUES.md`](KNOWN_ISSUES.md) and to an open issue.

### 1. Signed room membership — about 260 hours ([#2](https://github.com/Arkhanhel/Secretly/issues/2))

Today the relay decides who is in a room, so a malicious server could add a
member who then receives the room key. Members will sign membership changes,
and clients will refuse a member the server added on its own. This is new
protocol work in the client and the relay, with a migration for existing rooms.

### 2. Three rollouts — about 140 hours ([#3](https://github.com/Arkhanhel/Secretly/issues/3), [#4](https://github.com/Arkhanhel/Secretly/issues/4), [#5](https://github.com/Arkhanhel/Secretly/issues/5))

Refusing unsigned and legacy handshakes, deleting used one-time prekeys and
rotating signed prekeys, and making group-call encryption required are already
written but switched off, because people on old versions would lose delivery.
The work is measuring versions in the field, staged switching and
compatibility fixes.

### 3. Storage — about 100 hours ([#6](https://github.com/Arkhanhel/Secretly/issues/6), [#7](https://github.com/Arkhanhel/Secretly/issues/7))

Authenticated encryption for the Android secret store, and encryption of the
local server backups.

## How we report

An entry counts as closed by the rule `KNOWN_ISSUES.md` already uses: when the
fix reaches people, not when the code is written.

A public report will be published in this repository at the end of the funded
period: what was spent, what each part took in hours, and what is still open.

## Donations

Donations of any size go to server costs:
[donorbox.org/donate-to-secretly](https://donorbox.org/donate-to-secretly).
