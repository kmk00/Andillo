import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/mobile/data/mobile_card_export_service.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/glass_surface.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MobileExportScreen extends ConsumerStatefulWidget {
  const MobileExportScreen({super.key});

  @override
  ConsumerState<MobileExportScreen> createState() => _MobileExportScreenState();
}

class _MobileExportScreenState extends ConsumerState<MobileExportScreen> {
  List<DeckNode> _decks = const [];
  String? _deckId;
  var _loading = true;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  Future<void> _load() async {
    try {
      final decks = await ref.read(miningRepositoryProvider).getDecks();
      if (!mounted) {
        return;
      }
      setState(() {
        _decks = decks;
        _deckId = decks.isEmpty ? null : decks.first.id;
        _loading = false;
      });
    } on Object catch (error) {
      if (mounted) {
        setState(() => _loading = false);
        _show('$error');
      }
    }
  }

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    final deckId = _deckId;
    if (deckId == null) {
      return;
    }
    final location = await getSaveLocation(
      suggestedName: 'andillo-cards.html',
      acceptedTypeGroups: const [
        XTypeGroup(label: 'HTML', extensions: ['html', 'htm']),
      ],
    );
    if (location == null) {
      return;
    }
    setState(() => _busy = true);
    try {
      DeckNode? deck;
      for (final item in _decks) {
        if (item.id == deckId) {
          deck = item;
          break;
        }
      }
      final result = await ref
          .read(mobileCardExportServiceProvider)
          .export(
            deckId: deckId,
            deckName: deck?.displayPath,
            output: File(location.path),
          );
      if (mounted) {
        _show(
          '${l10n.mobileExportDone} · ${result.cards} · ${result.file.path}',
        );
      }
    } on Object catch (error) {
      if (mounted) {
        _show('$error');
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _show(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);

    return BannerScaffold(
      appBar: AppBar(
        title: Text(l10n.mobileExportTitle),
        actions: const [HomeButton()],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (_decks.isEmpty)
                  Center(
                    child: Text(
                      l10n.decksNoDecks,
                      style: TextStyle(color: colors.textMuted),
                    ),
                  )
                else
                  GlassSurface(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.mobileExportTitle,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.mobileExportDescription,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _deckId,
                          decoration: InputDecoration(
                            labelText: l10n.mobileExportChooseDeck,
                            border: const OutlineInputBorder(),
                          ),
                          items: [
                            for (final deck in _decks)
                              DropdownMenuItem(
                                value: deck.id,
                                child: Text(
                                  '${deck.displayPath} · '
                                  '${l10n.decksCardsCount(deck.noteCount)}',
                                ),
                              ),
                          ],
                          onChanged: _busy
                              ? null
                              : (value) => setState(() => _deckId = value),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _busy ? null : _export,
                          icon: const Icon(Icons.phone_android_outlined),
                          label: Text(l10n.mobileExportButton),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _busy
                              ? null
                              : () => context.push('/settings/phone'),
                          icon: const Icon(Icons.wifi_outlined),
                          label: Text(l10n.mobileBrowseOnPhone),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  l10n.mobileExportWarning,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
    );
  }
}
