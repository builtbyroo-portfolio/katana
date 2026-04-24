# CLAUDE.md — katana (Sharon-Needles fork)

## What katana Does

katana is a next-generation web crawler and spider from ProjectDiscovery with support for both standard HTTP crawling and JavaScript rendering via headless Chrome. It discovers URLs, parameters, forms, endpoints, and JS-rendered content automatically.

Official upstream: https://github.com/projectdiscovery/katana

---

## What Was Changed in This Fork

- Added `katana-social.sh` — a wrapper script focused on social engineering attack surface discovery (open redirect parameters, OAuth/auth endpoints)
- Added `ENHANCEMENTS.md` — documents the wrapper and SE use cases
- No Go source files modified — this fork is additive only

---

## Build

```bash
go build ./cmd/katana/
# Binary lands at ./katana
```

Requires Go 1.21+. Dependencies managed via `go.mod`.

---

## Key Flags

```bash
# Basic crawl
katana -u https://example.com -depth 2 -silent

# With JavaScript rendering
katana -u https://example.com -depth 2 -jc -silent

# From a list of URLs
katana -list urls.txt -depth 2 -silent

# Select specific output fields
katana -u https://example.com -field url,path,qurl

# Show only URLs with query parameters
katana -u https://example.com -filter-regex '.*\?.*'

# Headless mode (full JS render, slower)
katana -u https://example.com -headless -depth 2
```

Common field values for `-field`: `url`, `path`, `fqdn`, `rdn`, `rurl`, `qurl`, `file`, `key`, `value`, `kv`, `dir`, `udir`

---

## Integration with social.sh

katana feeds two phases of the social engineering surface hunter:

### Phase 4 — Open Redirect Discovery
`katana-social.sh` crawls the target and filters for URLs containing redirect-related parameters:
- `next`, `redirect`, `return`, `url`, `goto`, `target`, `redir`, `destination`, `back`, `continue`, `forward`, `location`, `path`

These are passed downstream to open redirect testing tools.

### Phase 6 — Reverse Tabnabbing
`katana-social.sh` surfaces auth and OAuth endpoints where `target="_blank"` links and `window.open()` calls are most impactful:
- `/oauth/`, `/auth/`, `/login`, `/signin`, `/sso/`, `/callback`, `/authorize`, `/token`

---

## katana-social.sh Usage

```bash
# Basic
./katana-social.sh -u https://example.com

# With depth and output file
./katana-social.sh -u https://example.com -d 3 -o crawl.txt
```

See `ENHANCEMENTS.md` for full details.
