# Phone access (browser/PWA companion)

Andillo can serve a read-only card browser from the desktop app to a phone on
the same local network. This is **not** the native mobile companion app from
issue #8: there is no account sign-in, no synced mobile database and no write
access. It is the practical next step after the standalone HTML export and
reuses the same self-contained browser UI.

## Using it

1. Open **Settings → Phone access** (or **Decks → Mobile export → Browse on
   phone**).
2. Pick a deck, the network interface and a port (default `8642`), then choose
   **Start phone server**.
3. Copy the **Recommended** phone link and open it in the phone's browser on the
   same Wi-Fi or Ethernet network.
4. If the link does not open, open the token-free health URL
   (`http://<recommended-ip>:<port>/health`) on the phone and use the
   troubleshooting list on the screen.
5. Choose **Add to Home Screen** in the phone browser for a shortcut.
6. Choose **Stop server** when finished. Closing Andillo also stops the server.

The interface picker only lists physical Wi-Fi and Ethernet addresses. Loopback,
link-local (`169.254.x.x`), Docker/bridge (`172.17–31.x`), veth, VPN/tunnel and
Tailscale addresses are filtered out so the phone is never given a link it
cannot reach. The best candidate is marked **Recommended** and shown first.
Choosing **All interfaces** keeps the old `0.0.0.0` behaviour; choosing a
specific address binds the server to that interface only.

## Diagnostics

While the server runs, the screen shows:

- the bound address and port,
- the recommended interface label (for example `Wi-Fi · 192.168.1.110`),
- a token-free **Phone check** URL (`/health`) that returns a small JSON
  response when the phone can reach the desktop,
- the number of requests received, the time of the last request and the client
  IP,
- a **Refresh diagnostics** button.

The token-gated diagnostics endpoint `/<token>/health` additionally reports the
bind address, recommended URL/interface, request count and last request
path/IP/time. The public `/health` route never exposes card data.

## Troubleshooting

- Use the `192.168.x` or `10.x` link, never `127.0.0.1` or a `172.x` Docker
  address.
- The phone and computer must be on the same Wi-Fi/VLAN; guest networks and AP
  isolation usually block client-to-client traffic.
- Allow TCP port `8642` (or the chosen port) in the computer firewall. On Linux
  with `ufw` enabled, the phone access screen detects it and shows a **Firewall
  may be blocking port 8642** warning with an **Allow port in firewall** button.
  The button first runs `pkexec ufw allow 8642/tcp`, which asks for your
  administrator password through the desktop polkit prompt.

  Some desktops (Cinnamon in particular) do not run a polkit authentication
  agent, so `pkexec` can fail with *No authentication agent found*. The warning
  panel therefore also offers, in order:

  1. **Use password dialog** — runs `sudo -A ufw allow 8642/tcp` with a
     temporary askpass script that opens a `zenity` (or `kdialog`) password
     prompt. The script is owner-only and deleted afterwards.
  2. **Open terminal to allow port** — opens the first available terminal
     (`x-terminal-emulator`, `gnome-terminal`, `konsole`, `xfce4-terminal` or
     `mate-terminal`) with the same sudo command, so you can type the password
     there.
  3. The copyable manual command:

  ```bash
  sudo ufw allow 8642/tcp
  ```

  Use the port shown in the app if you changed it from the default. The app
  never changes the firewall on its own; every attempt starts from a button
  press. Cancelling the password prompt does not retry automatically.
- If two interfaces share a `/24` (for example Ethernet `192.168.1.109` and
  Wi-Fi `192.168.1.110`), the screen shows a hint: the phone must be on that LAN
  and you should copy only the address the phone can actually reach.
- Turn off VPNs and try again; some VPN clients route the listening socket into
  another network namespace.
- If **Requests received** stays at `0` after opening the link, the phone never
  reached the desktop — fix the network/firewall before changing the token. After
  allowing the port, press **Refresh diagnostics**; the server does not need to
  be restarted.

The screen shows the same troubleshooting block, so the information is
available where the link is copied.

## What the phone can do

- Browse the selected deck as a searchable card list.
- Open a card to read the expression, reading, sentence, translation, notes,
  tags, definitions and source.
- View embedded card images up to 2 MB each.
- Work read-only. There is no grading, editing, deleting, mining or settings UI,
  and no request can change SRS state.

The HTML is self-contained: card content and images are embedded, so once the
page is loaded it can be browsed without further network requests. The layout is
responsive: the page scrolls with the phone, respects `env(safe-area-inset-*)`
for notches/home indicators, and opens a card detail in a full-screen dialog on
small screens (with a close button, backdrop tap and reduced-motion support).
The server also exposes a web app manifest, a service worker with a versioned
shell cache (`andillo-<token>-v2`), mobile meta tags and an app icon.

## Security model

- The server binds to all IPv4 interfaces (`0.0.0.0`) by default so the phone can
  reach it, or to the single interface selected in the picker. Use the operating
  system firewall to restrict the port if the LAN is not trusted.
- Every card route is gated by a random 24-character token in the first path
  segment. A missing or wrong token returns `404`.
- The only token-free route is `GET /health`, which returns `{status, app,
  message}` and no card data.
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
  LAN HTTP it is usually skipped. When it does register, it caches the page
  shell and serves the last navigation from `andillo-<token>-v2` offline.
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
  URL generation, port conflicts, interface filtering/ranking, the public
  `/health` probe, diagnostics counters, Linux UFW detection/allow/askpass
  helpers and HTML/PWA rendering.
- Widget tests cover start/stop, the interface picker, the recommended link,
  diagnostics and troubleshooting, the firewall panel and the empty-deck state
  without opening a public port (the test factory binds loopback).
- Screenshots and logs are under
  `.docs/agent-screenshots/mobile-server/`; the 2026-12 review captures
  `06-phone-access.png`, `25-pwa-mobile-list.png` and
  `26-pwa-mobile-detail.png` are in
  `.docs/agent-screenshots/features-2026-12/`.
