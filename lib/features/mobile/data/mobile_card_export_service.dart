import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<MobileCardExportService> mobileCardExportServiceProvider =
    Provider<MobileCardExportService>(
      (ref) => MobileCardExportService(
        reviews: ref.watch(reviewRepositoryProvider),
        store: ref.watch(mediaStoreProvider),
      ),
    );

class MobileExportResult {
  const MobileExportResult({
    required this.file,
    required this.cards,
    required this.bytes,
  });

  final File file;
  final int cards;
  final int bytes;
}

/// Builds a self-contained, read-only mobile card browser as a single HTML file.
///
/// This is the first step toward the mobile companion app: the user can copy
/// the file to a phone and browse cards without changing any SRS state.
class MobileCardExportService {
  MobileCardExportService({required this.reviews, required this.store});

  final ReviewRepository reviews;
  final MediaStore store;

  Future<MobileExportResult> export({
    required String deckId,
    required File output,
    String? deckName,
    int limit = 200,
  }) async {
    final built = await _build(
      deckId: deckId,
      deckName: deckName,
      limit: limit,
    );
    await output.parent.create(recursive: true);
    await output.writeAsString(built.html);
    return MobileExportResult(
      file: output,
      cards: built.cards,
      bytes: built.html.length,
    );
  }

  /// Builds the self-contained read-only browser HTML without writing a file.
  ///
  /// The LAN server uses this directly so it can reuse the exact same card
  /// rendering, search and offline data as the downloadable export.
  Future<String> buildHtml({
    required String deckId,
    String? deckName,
    int limit = 200,
    bool pwa = false,
  }) async {
    final built = await _build(
      deckId: deckId,
      deckName: deckName,
      limit: limit,
      pwa: pwa,
    );
    return built.html;
  }

  Future<({String html, int cards})> _build({
    required String deckId,
    String? deckName,
    int limit = 200,
    bool pwa = false,
  }) async {
    final items = await reviews.browseCards(deckId: deckId, limit: limit);
    final cards = <Map<String, Object?>>[];
    for (final item in items) {
      final image = item.media['image'];
      String? imageData;
      if (image != null) {
        final file = store.fileFor(image);
        if (file.existsSync() && file.lengthSync() <= 2 * 1024 * 1024) {
          imageData =
              'data:${image.mime};base64,'
              '${base64Encode(await file.readAsBytes())}';
        }
      }
      cards.add({
        'expression': item.note.expression,
        'reading': item.note.reading,
        'sentence': item.note.sentence,
        'translation': item.note.translation,
        'notes': item.note.notes,
        'cardType': item.card.cardType,
        'tags': item.tags,
        'source': [
          if (item.note.sourceTitle != null) item.note.sourceTitle,
          if (item.note.sourceEpisodeLabel != null)
            item.note.sourceEpisodeLabel,
        ].join(' · '),
        'definitions': [
          for (final definition in item.definitions)
            {
              'source': definition.source,
              'text': definition.definitions.join('\n'),
            },
        ],
        'image': imageData,
      });
    }

    final data = jsonEncode({
      'deck': deckName ?? 'Andillo',
      'cards': cards,
      'exportedAt': DateTime.now().toIso8601String(),
      'readOnly': true,
    }).replaceAll('<', r'\u003c');
    return (html: _html(data, pwa: pwa), cards: cards.length);
  }

  static String _html(String data, {required bool pwa}) {
    return '''
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="theme-color" content="#07120c">
<meta name="description" content="Read-only Andillo card browser">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<meta name="apple-mobile-web-app-title" content="Andillo">
${pwa ? '<link rel="manifest" href="manifest.webmanifest">\n<link rel="apple-touch-icon" href="icon-512.png">' : ''}
<title>Andillo cards</title>
<style>
:root { color-scheme: dark; --bg:#07120c; --panel:#10251a; --line:#24402e;
  --text:#e8f4ea; --muted:#9bb7a3; --accent:#72e0a0; }
* { box-sizing: border-box; }
body { margin:0; background:linear-gradient(160deg,#07120c,#0c1b12 55%,#13251a);
  color:var(--text); font:15px/1.5 system-ui,-apple-system,"Noto Sans JP",sans-serif; }
header { position:sticky; top:0; z-index:2; padding:14px 16px 10px;
  background:rgba(7,18,12,.88); backdrop-filter:blur(14px);
  border-bottom:1px solid var(--line); }
h1 { margin:0 0 10px; font-size:20px; }
.search { width:100%; padding:11px 12px; border-radius:12px; border:1px solid var(--line);
  background:var(--panel); color:var(--text); font-size:16px; }
main { max-width:760px; margin:0 auto; padding:12px 12px 48px; }
.card { display:flex; gap:10px; width:100%; text-align:left; padding:10px;
  margin:0 0 8px; border:1px solid var(--line); border-radius:14px;
  background:var(--panel); color:var(--text); }
.card:active { border-color:var(--accent); }
.thumb { width:72px; height:44px; flex:0 0 72px; border-radius:8px; object-fit:cover;
  background:#1a3324; }
.card-body { min-width:0; flex:1; }
.expression { font-size:17px; font-weight:700; color:var(--accent); }
.meta { color:var(--muted); font-size:12px; margin-top:2px; }
.sentence { margin-top:4px; color:var(--muted); overflow:hidden;
  display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; }
dialog { width:min(680px,92vw); max-height:86vh; padding:0; border:1px solid var(--line);
  border-radius:18px; background:var(--panel); color:var(--text); }
.detail { padding:18px; overflow:auto; max-height:86vh; }
.detail h2 { margin:0 0 4px; color:var(--accent); font-size:24px; }
.pill { display:inline-block; padding:2px 8px; margin:0 4px 4px 0; border-radius:999px;
  background:#1a3324; color:var(--muted); font-size:12px; }
.jp { font-size:20px; line-height:1.7; margin:12px 0; }
.source { color:var(--muted); font-size:12px; margin-top:14px; }
.defs { margin:12px 0 0; padding:12px; border-radius:12px; background:#0b1c12;
  border:1px solid var(--line); }
.defs h3 { margin:0 0 6px; color:var(--muted); font-size:12px; text-transform:uppercase; }
.defs p { margin:0 0 8px; white-space:pre-wrap; }
.close { position:sticky; bottom:0; width:100%; padding:14px; border:0;
  background:#173322; color:var(--accent); font-size:16px; font-weight:700; }
.empty { color:var(--muted); text-align:center; padding:40px 12px; }
</style>
</head>
<body>
<header><h1 id="title">Andillo cards</h1>
<input id="search" class="search" type="search" placeholder="Search word, sentence or tag">
</header>
<main id="list"></main>
<dialog id="dialog"><div class="detail" id="detail"></div><button class="close" id="close">Close</button></dialog>
<script id="data" type="application/json">$data</script>
<script>
const payload = JSON.parse(document.getElementById('data').textContent);
const pwa = $pwa;
const list = document.getElementById('list');
const dialog = document.getElementById('dialog');
const detail = document.getElementById('detail');
document.getElementById('title').textContent = payload.deck;
function esc(value) { return String(value ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c])); }
function render(cards) {
  list.innerHTML = '';
  if (!cards.length) {
    list.innerHTML = '<div class="empty">' + (payload.cards.length
      ? 'No cards match this search.'
      : 'No cards in this deck yet.') + '</div>';
    return;
  }
  for (const [index, card] of cards.entries()) {
    const button = document.createElement('button');
    button.className = 'card';
    button.innerHTML = (card.image ? '<img class="thumb" src="' + card.image + '" alt="">' : '<div class="thumb"></div>') +
      '<div class="card-body"><div class="expression">' + esc(card.expression) + '</div>' +
      '<div class="meta">' + esc(card.reading || card.cardType) + '</div>' +
      '<div class="sentence">' + esc(card.sentence) + '</div></div>';
    button.onclick = () => openCard(card);
    list.appendChild(button);
  }
}
function openCard(card) {
  detail.innerHTML = '<h2>' + esc(card.expression) + '</h2>' +
    (card.reading ? '<div class="meta">' + esc(card.reading) + '</div>' : '') +
    (card.image ? '<img src="' + card.image + '" style="width:100%;border-radius:12px;margin:10px 0" alt="">' : '') +
    '<div class="jp">' + esc(card.sentence) + '</div>' +
    (card.translation ? '<div class="sentence">' + esc(card.translation) + '</div>' : '') +
    '<div>' + (card.tags || []).map(tag => '<span class="pill">' + esc(tag) + '</span>').join('') + '</div>' +
    (card.definitions && card.definitions.length ? '<div class="defs"><h3>Definitions</h3>' +
      card.definitions.map(def => '<h3>' + esc(def.source) + '</h3><p>' + esc(def.text) + '</p>').join('') + '</div>' : '') +
    (card.notes ? '<div class="defs"><h3>Notes</h3><p>' + esc(card.notes) + '</p></div>' : '') +
    (card.source ? '<div class="source">Source: ' + esc(card.source) + '</div>' : '');
  dialog.showModal();
}
document.getElementById('close').onclick = () => dialog.close();
const search = document.getElementById('search');
search.addEventListener('input', () => {
  const q = search.value.trim().toLowerCase();
  render(payload.cards.filter(card => [card.expression, card.reading, card.sentence,
    card.translation, ...(card.tags || [])].join(' ').toLowerCase().includes(q)));
});
render(payload.cards);
if (pwa && 'serviceWorker' in navigator) {
  window.addEventListener('load', () => {
    navigator.serviceWorker.register('sw.js').catch(() => {});
  });
}
</script>
</body>
</html>
''';
  }
}
