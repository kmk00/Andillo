import 'dart:async';

import 'package:andillo/features/mobile/data/mobile_card_export_service.dart';
import 'package:andillo/features/mobile/data/mobile_card_server.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MobileServerState {
  const MobileServerState({
    this.isStarting = false,
    this.info,
    this.error,
    this.deckId,
    this.deckName,
  });

  final bool isStarting;
  final MobileCardServerInfo? info;
  final String? error;
  final String? deckId;
  final String? deckName;

  bool get isRunning => info != null;

  int? get port => info?.port;

  List<Uri> get lanUrls => info?.lanUrls ?? const [];

  Uri? get localUrl => info?.localUrl;

  Uri? get primaryUrl => info?.primaryUrl;
}

final NotifierProvider<MobileCardServerController, MobileServerState>
mobileCardServerControllerProvider =
    NotifierProvider<MobileCardServerController, MobileServerState>(
      MobileCardServerController.new,
    );

class MobileCardServerController extends Notifier<MobileServerState> {
  MobileCardServer? _server;

  @override
  MobileServerState build() {
    ref.onDispose(() => unawaited(_stopServer()));
    return const MobileServerState();
  }

  Future<void> start({
    required String deckId,
    required String deckName,
    required int port,
  }) async {
    if (state.isStarting) {
      return;
    }
    await _stopServer();
    state = MobileServerState(
      isStarting: true,
      deckId: deckId,
      deckName: deckName,
    );
    try {
      final server = ref.read(mobileCardServerFactoryProvider)(
        html: () => ref
            .read(mobileCardExportServiceProvider)
            .buildHtml(deckId: deckId, deckName: deckName, pwa: true),
        port: port,
      );
      final info = await server.start();
      _server = server;
      state = MobileServerState(info: info, deckId: deckId, deckName: deckName);
    } on Object catch (error) {
      state = MobileServerState(
        error: '$error',
        deckId: deckId,
        deckName: deckName,
      );
    }
  }

  Future<void> stop() async {
    final server = _server;
    _server = null;
    state = const MobileServerState();
    await server?.stop();
  }

  Future<void> _stopServer() async {
    final server = _server;
    _server = null;
    await server?.stop();
  }
}
