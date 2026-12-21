# Project decisions

Status: Phase 0 (discovery and legal). No request, matching or money features are built yet.

## Product
Matchmaking platform for people with opposite needs: one needs cash, the other needs money in a bank account. Users connect (in-app chat, masked calling) and settle directly with each other.

## Locked decisions
- Market: India (INR only).
- In-person exchanges only.
- Strictly non-custodial: the platform never collects, holds, verifies, processes or transfers money.
- Stack: Rails 8.1 + Hotwire (Turbo, Stimulus), PostgreSQL. No React for now; keep business logic in service objects so a JSON API can be added later.
- No commission tied to deal amounts. Free or flat fee only (to be confirmed).

## Open
- Revenue model, launch city, languages, starting caps (proposed Rs 25,000 per deal, Rs 1 lakh per user per month).
- Legal counsel and written opinion (see LEGAL.md).
- Ruby: 4.0.10 (3.2 is EOL; 3.4.7 and 4.0.3 have a critical CVE). Keep patched.

## Rule
No money-related feature (requests, matching, deals) is implemented until the legal opinion is received.
