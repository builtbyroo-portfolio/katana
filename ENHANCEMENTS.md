# ENHANCEMENTS — Sharon-Needles/katana

## Overview

This fork extends the upstream projectdiscovery/katana with a social engineering surface discovery wrapper. No Go source files were modified — all additions are bash scripts and documentation.

---

## katana-social.sh

**File**: `katana-social.sh`
**Purpose**: Wrap katana's crawler output to surface only content relevant to social engineering attack chains — specifically open redirect parameters and authentication endpoints.

### Why This Exists

Raw katana output is a flat list of every URL it crawled. For social engineering recon, only two categories matter:

1. **Open redirect parameters** — query parameters named `next`, `redirect`, `return`, `url`, `goto`, `target`, `redir`, `destination`, `back`, `continue`, `forward`, `location`, `path`. These are the inputs tested for open redirect vulnerabilities. An open redirect on an auth or login page enables phishing attacks where users see a legitimate domain in the URL bar before being forwarded to an attacker-controlled page.

2. **Auth/OAuth endpoints** — paths containing `oauth`, `auth`, `login`, `signin`, `sso`, `callback`, `authorize`, or `token`. These are high-value targets for reverse tabnabbing: if any page in the auth flow uses `target="_blank"` without `rel="noopener"`, the opened tab can navigate the parent window via `window.opener.location`.

### Usage

```bash
# Build katana first
go build ./cmd/katana/

# Basic run
./katana-social.sh -u https://example.com

# Deeper crawl with output saved
./katana-social.sh -u https://example.com -d 3 -o crawl_full.txt
```

### Output Format

```
[*] Crawling https://example.com (depth 2)...

[OPEN REDIRECT PARAMS]
https://example.com/login?next=https%3A%2F%2Fattacker.com
https://example.com/sso?redirect=https%3A%2F%2Fattacker.com

[OAUTH/AUTH ENDPOINTS]
https://example.com/oauth/authorize?client_id=...
https://example.com/auth/login
https://example.com/sso/callback

[ALL CRAWLED URLS: 412]
[*] Full crawl saved to crawl_full.txt
```

### Integration with social.sh

| social.sh Phase | How katana-social.sh Feeds It |
|----------------|-------------------------------|
| Phase 4 — Open Redirect | `[OPEN REDIRECT PARAMS]` output piped to redirect tester |
| Phase 6 — Reverse Tabnabbing | `[OAUTH/AUTH ENDPOINTS]` output used as high-priority targets for `target="_blank"` / `window.opener` checks |

### Binary Resolution

The script resolves the katana binary in order:
1. `./katana` — sibling binary in the same directory (preferred after local build)
2. `katana` in PATH — system-installed katana

If neither is found, it exits with an error and instructions to build.

---

## No Upstream Changes

All Go source files are unmodified. This fork is safe to rebase against upstream releases without conflict.
