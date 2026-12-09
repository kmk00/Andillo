import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/mobile/data/lan_interfaces.dart';
import 'package:andillo/features/mobile/data/mobile_card_server.dart';
import 'package:andillo/features/mobile/data/mobile_card_server_controller.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/glass_surface.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Starts a read-only HTTP card browser for phones on the local network.
class MobileServerScreen extends ConsumerStatefulWidget {
  const MobileServerScreen({super.key});

  @override
  ConsumerState<MobileServerScreen> createState() => _MobileServerScreenState();
}

class _MobileServerScreenState extends ConsumerState<MobileServerScreen> {
  final _portController = TextEditingController();
  List<DeckNode> _decks = const [];
  List<LanAddress> _interfaces = const [];
  String? _deckId;

  /// Null means "listen on every interface".
  String? _bindAddress;
  var _loading = true;
  var _loadError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  @override
  void dispose() {
    _portController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final repository = ref.read(miningRepositoryProvider);
      final decks = await repository.getDecks();
      final prefs = await ref.read(preferencesRepositoryProvider).load();
      final interfaces = await ref
          .read(mobileCardServerControllerProvider.notifier)
          .discoverInterfaces();
      if (!mounted) {
        return;
      }
      final activeDeck = ref.read(mobileCardServerControllerProvider).deckId;
      final selected = decks.any((deck) => deck.id == activeDeck)
          ? activeDeck
          : decks.isEmpty
          ? null
          : decks.first.id;
      final runningInfo = ref.read(mobileCardServerControllerProvider).info;
      setState(() {
        _decks = decks;
        _deckId = selected;
        _interfaces = interfaces;
        _bindAddress =
            runningInfo != null && runningInfo.bindAddress != '0.0.0.0'
            ? runningInfo.bindAddress
            : null;
        _portController.text = prefs.mobileServerPort.toString();
        _loading = false;
        _loadError = false;
      });
    } on Object {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = true;
        });
      }
    }
  }

  Future<void> _start() async {
    final l10n = AppLocalizations.of(context);
    final deckId = _deckId;
    if (deckId == null) {
      return;
    }
    final port = int.tryParse(_portController.text.trim());
    if (port == null || port < 1 || port > 65535) {
      _show(l10n.mobileServerInvalidPort);
      return;
    }
    DeckNode? deck;
    for (final item in _decks) {
      if (item.id == deckId) {
        deck = item;
        break;
      }
    }
    await ref.read(preferencesRepositoryProvider).setMobileServerPort(port);
    ref.invalidate(appPreferencesProvider);
    await ref
        .read(mobileCardServerControllerProvider.notifier)
        .start(
          deckId: deckId,
          deckName: deck?.displayPath ?? 'Andillo',
          port: port,
          bindAddress: _bindAddress,
        );
  }

  Future<void> _stop() {
    return ref.read(mobileCardServerControllerProvider.notifier).stop();
  }

  Future<void> _copyLink(Uri url) async {
    await Clipboard.setData(ClipboardData(text: url.toString()));
    if (mounted) {
      _show(AppLocalizations.of(context).mobileServerCopied);
    }
  }

  void _show(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(mobileCardServerControllerProvider);
    final colors = context.andillo;

    return BannerScaffold(
      appBar: AppBar(
        title: Text(l10n.mobileServerTitle),
        actions: const [HomeButton()],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: _loadError
                        ? _messagePanel(
                            l10n.mobileServerError('—'),
                            error: true,
                          )
                        : _decks.isEmpty
                        ? _emptyDeckPanel(l10n)
                        : _serverPanel(l10n, state),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: _troubleshooting(
                      l10n,
                      int.tryParse(_portController.text.trim()) ??
                          defaultMobileCardServerPort,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Text(
                      l10n.mobileServerReadOnly,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.textMuted),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _emptyDeckPanel(AppLocalizations l10n) {
    return GlassSurface(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.mobileServerTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.mobileServerNoDeck,
            style: TextStyle(color: context.andillo.textMuted),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: () => context.push('/decks'),
              icon: const Icon(Icons.style_outlined),
              label: Text(l10n.mobileServerOpenDecks),
            ),
          ),
        ],
      ),
    );
  }

  Widget _messagePanel(String message, {bool error = false}) {
    return GlassSurface(
      padding: const EdgeInsets.all(18),
      child: Text(
        message,
        style: TextStyle(
          color: error ? context.andillo.coral : context.andillo.textMuted,
        ),
      ),
    );
  }

  Widget _serverPanel(AppLocalizations l10n, MobileServerState state) {
    final running = state.isRunning;
    final busy = state.isStarting;
    final theme = Theme.of(context);
    final colors = context.andillo;

    return GlassSurface(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.mobileServerTitle, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            l10n.mobileServerDescription,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _deckId,
            decoration: InputDecoration(
              labelText: l10n.mobileServerChooseDeck,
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
            onChanged: running || busy
                ? null
                : (value) => setState(() => _deckId = value),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey(_bindAddress),
            initialValue:
                _interfaces.any(
                  (interface) => interface.address == _bindAddress,
                )
                ? _bindAddress
                : 'any',
            decoration: InputDecoration(
              labelText: l10n.mobileServerInterface,
              helperText: l10n.mobileServerInterfaceHint,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(
                value: 'any',
                child: Text(l10n.mobileServerInterfaceAny),
              ),
              for (final interface in _interfaces)
                DropdownMenuItem(
                  value: interface.address,
                  child: Text(interface.label),
                ),
            ],
            onChanged: running || busy
                ? null
                : (value) => setState(
                    () => _bindAddress = value == 'any' ? null : value,
                  ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 130,
                child: TextField(
                  controller: _portController,
                  enabled: !running && !busy,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.mobileServerPort,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: busy
                      ? null
                      : running
                      ? _stop
                      : _start,
                  icon: Icon(
                    running ? Icons.stop_circle_outlined : Icons.play_arrow,
                  ),
                  label: Text(
                    running ? l10n.mobileServerStop : l10n.mobileServerStart,
                  ),
                ),
              ),
            ],
          ),
          if (busy) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text(
              l10n.mobileServerStarting,
              style: TextStyle(color: colors.textMuted),
            ),
          ],
          if (state.error != null) ...[
            const SizedBox(height: 16),
            Text(
              l10n.mobileServerError(state.error!),
              style: TextStyle(color: colors.coral),
            ),
          ],
          if (running) ...[
            const SizedBox(height: 18),
            Text(
              l10n.mobileServerRunning(state.port ?? 0),
              style: theme.textTheme.titleSmall?.copyWith(
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.mobileServerTokenUrl,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            for (final link in state.lanLinks) ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                link.label,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: link.isRecommended
                                      ? colors.primary
                                      : colors.textMuted,
                                ),
                              ),
                            ),
                            if (link.isRecommended) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primary.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  l10n.mobileServerRecommended,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        SelectableText(
                          link.uri.toString(),
                          style: TextStyle(
                            fontFamily: 'monospace',
                            color: link.isRecommended ? null : colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.mobileServerCopy,
                    onPressed: () => _copyLink(link.uri),
                    icon: const Icon(Icons.copy_all_outlined, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            if (state.lanLinks.isEmpty) ...[
              const SizedBox(height: 6),
              Text(
                l10n.mobileServerNoNetwork,
                style: TextStyle(color: colors.coral),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              l10n.mobileServerLocalUrl,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
            SelectableText(
              state.localUrl?.toString() ?? '—',
              style: TextStyle(
                fontFamily: 'monospace',
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: 18),
            _diagnostics(l10n, state),
          ],
          if (!running &&
              !busy &&
              state.info == null &&
              state.error == null) ...[
            const SizedBox(height: 12),
            Text(
              l10n.mobileServerStopped,
              style: TextStyle(color: colors.textMuted),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            l10n.mobileServerPwaHint,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textFaint),
          ),
        ],
      ),
    );
  }

  Widget _diagnostics(AppLocalizations l10n, MobileServerState state) {
    final theme = Theme.of(context);
    final colors = context.andillo;
    final stats = state.stats;
    final lastRequest = stats.lastRequestAt;
    final time = lastRequest == null
        ? null
        : MaterialLocalizations.of(context)
              .formatTimeOfDay(TimeOfDay.fromDateTime(lastRequest.toLocal()));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.mobileServerDiagnostics, style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          Text(
            l10n.mobileServerBindAddress(
              state.bindAddress ?? '0.0.0.0',
              state.port ?? 0,
            ),
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 10),
          Text(l10n.mobileServerPhoneCheck, style: theme.textTheme.labelMedium),
          Text(
            l10n.mobileServerPhoneCheckHint,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 4),
          SelectableText(
            state.healthUrl?.toString() ?? '—',
            style: const TextStyle(fontFamily: 'monospace'),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.mobileServerRequestCount(stats.requestCount),
            style: theme.textTheme.bodySmall?.copyWith(
              color: stats.hasRequest ? colors.primary : colors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            time == null
                ? l10n.mobileServerNoRequests
                : l10n.mobileServerLastRequest(
                    time,
                    stats.lastRequestIp ?? '—',
                  ),
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => ref
                  .read(mobileCardServerControllerProvider.notifier)
                  .refreshDiagnostics(),
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l10n.mobileServerRefreshDiagnostics),
            ),
          ),
        ],
      ),
    );
  }

  Widget _troubleshooting(AppLocalizations l10n, int port) {
    final theme = Theme.of(context);
    final colors = context.andillo;
    return GlassSurface(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.help_outline, size: 20, color: colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.mobileServerTroubleshooting,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _tip(l10n.mobileServerTipSameNetwork),
          _tip(l10n.mobileServerTipSameWifi),
          _tip(l10n.mobileServerTipFirewall(port)),
          _tip(l10n.mobileServerTipVpn),
        ],
      ),
    );
  }

  Widget _tip(String text) {
    final colors = context.andillo;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: colors.textMuted),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
