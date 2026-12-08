# Phone access (browser/PWA companion)

Andillo can serve a read-only card browser from the desktop app to a phone on
the same local network. This is **not** the native mobile companion app from
issue #8: there is no account sign-in, no synced mobile database and no write
access. It is the practical next step after the standalone HTML export and
reuses the same self-contained browser UI.

## Using it

1. Open **Settings → Phone access** (or **Decks → Mobile export → Browse on
   phone**).
2. Pick a deck and a port (default `8642`), then choose **Start phone server**.
3. Copy the phone link and open it in the phone's browser on the same Wi-Fi or
   Ethernet network.
4. Choose **Add to Home Screen** in the phone browser for a shortcut.
5. Choose **Stop server** when finished. Closing Andillo also stops the server.

The screen shows every detected LAN IPv4 address plus a loopback URL for the
desktop itself. If no LAN address is detected, the server still starts but only
the loopback URL can be used until the machine joins a network.

## What the phone can do

- Browse the selected deck as a searchable card list.
- Open a card to read the expression, reading, sentence, translation, notes,
  tags, definitions and source.
- View embedded card images up to 2 MB each.
- Work read-only. There is no grading, editing, deleting, mining or settings UI,
  and no request can change SRS state.

The HTML is self-contained: card content and images are embedded, so once the
page is loaded it can be browsed without further network requests. The server
also exposes a web app manifest, a service worker, mobile meta tags and an app
icon.

## Security model

- The server binds to all IPv4 interfaces (`0.0.0.0`) so the phone can reach it.
  Use the operating system firewall to restrict the port if the LAN is not
  trusted.
- Every route is gated by a random 24-character token in the first path
  segment. A missing or wrong token returns `404`.
- The token rotates when the server is started again.
- Requests without a token, non-GET/HEAD requests and unknown paths are
  rejected.
- Responses set `X-Content-Type-Options: nosniff`, `Referrer-Policy:
  no-referrer` and `X-Frame-Options: DENY`.
- The transport is plain HTTP. It is intended for a trusted home/office LAN,
  not the public internet. Anyone who learns the token URL can read the deck.
- The token can leak through browser history, screenshots or a shared link.
  Stop the server or restart it to invalidate the current link.
- There is no telemetry, cloud upload or account authentication in this path.

## PWA and offline limitations

The manifest and mobile meta tags make the page suitable for an
"Add to Home Screen" shortcut. Full installable-PWA behaviour (service worker
caching, standalone launch) requires a secure context. Browsers treat plain
`http://192.168.x.x` LAN URLs as insecure, so:

- iOS Safari can add a home-screen shortcut and `apple-mobile-web-app-capable`
  applies.
- Android Chrome may add a simple shortcut rather than an installable WebAPK.
- The service worker registers only where the browser allows it; over plain
  LAN HTTP it is usually skipped.
- Once the page itself is loaded, its embedded cards remain readable offline.

Serving HTTPS with a certificate the phone trusts, or exposing the server
through a trusted reverse proxy, is left for a future iteration.

## Limits and remaining gaps

This companion is intentionally small:

- One selected deck per server instance; not the full synced deck tree.
- Search covers expression, reading, sentence, translation and tags, but there
  is no separate deck/tag filter UI.
- At most 200 cards are exported per deck and images larger than 2 MB are
  skipped.
- Audio is not served or played.
- IPv4 LAN only; no IPv6, mDNS discovery, QR code or port forwarding.
- No HTTPS and no per-device authorization beyond the token URL.
- No background auto-start after an app restart.
- It is not a native Android/iOS app and does not share a synced mobile
  database.

A native companion and multi-device sync still need:

- a stable read-only sync API or shared snapshot format with authentication;
- token/account storage on the phone and a sync/offline cache with conflict
  handling;
- native screens for the synced deck tree, note search, tags, thumbnails and
  media;
- a decision on Flutter code/model reuse versus a native stack;
- mobile release packaging, signing and update distribution.

The existing cloud-folder snapshot sync uploads a complete backup and stages a
restore on the next desktop start. It is not a live multi-device sync protocol
and does not power this LAN browser.

## Verification

- Unit tests cover token gating, redirects, manifest/service-worker routes,
  URL generation, port conflicts and HTML/PWA rendering.
- Widget tests cover start/stop and the empty-deck state without opening a
  public port (the test factory binds loopback).
- Screenshots and logs are under
  `.docs/agent-screenshots/mobile-server/`.
