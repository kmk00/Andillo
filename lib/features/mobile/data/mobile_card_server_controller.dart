import 'dart:async';
import 'dart:io';

import 'package:andillo/features/mobile/data/lan_interfaces.dart';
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
    this.stats = const MobileCardServerStats(),
    this.lanInterfaces = const [],
  });

  final bool isStarting;
  final MobileCardServerInfo? info;
  final String? error;
  final String? deckId;
  final String? deckName;
  final MobileCardServerStats stats;

  /// Interfaces discovered on this machine, shown before the server starts.
  final List<LanAddress> lanInterfaces;

  bool get isRunning => info != null;

  int? get port => info?.port;

  List<Uri> get lanUrls => info?.lanUrls ?? const [];

  List<MobileServerUrl> get lanLinks => info?.lanLinks ?? const [];

  Uri? get localUrl => info?.localUrl;

  Uri? get primaryUrl => info?.primaryUrl;

  Uri? get healthUrl => info?.healthUrl;

  String? get recommendedLabel => info?.primaryLabel;

  String? get bindAddress => info?.bindAddress;

  MobileServerState copyWith({
    bool? isStarting,
    MobileCardServerInfo? info,
    String? error,
    String? deckId,
    String? deckName,
    MobileCardServerStats? stats,
    List<LanAddress>? lanInterfaces,
  }) {
    return MobileServerState(
      isStarting: isStarting ?? this.isStarting,
      info: info ?? this.info,
      error: error ?? this.error,
      deckId: deckId ?? this.deckId,
      deckName: deckName ?? this.deckName,
      stats: stats ?? this.stats,
      lanInterfaces: lanInterfaces ?? this.lanInterfaces,
    );
  }
}

final NotifierProvider<MobileCardServerController, MobileServerState>
mobileCardServerControllerProvider =
    NotifierProvider<MobileCardServerController, MobileServerState>(
      MobileCardServerController.new,
    );

/// Discovery seam so widget tests do not touch the real network interfaces.
final Provider<Future<List<LanAddress>> Function()>
lanInterfaceDiscoveryProvider = Provider<Future<List<LanAddress>> Function()>(
  (ref) => LanInterfaceDiscovery.discover,
);

class MobileCardServerController extends Notifier<MobileServerState> {
  MobileCardServer? _server;

  @override
  MobileServerState build() {
    ref.onDispose(() => unawaited(_stopServer()));
    return const MobileServerState();
  }

  Future<List<LanAddress>> discoverInterfaces() async {
    final interfaces = await ref.read(lanInterfaceDiscoveryProvider)();
    state = state.copyWith(lanInterfaces: interfaces);
    return interfaces;
  }

  Future<void> start({
    required String deckId,
    required String deckName,
    required int port,
    String? bindAddress,
  }) async {
    if (state.isStarting) {
      return;
    }
    await _stopServer();
    state = MobileServerState(
      isStarting: true,
      deckId: deckId,
      deckName: deckName,
      lanInterfaces: state.lanInterfaces,
    );
    try {
      final server = ref.read(mobileCardServerFactoryProvider)(
        html: () => ref
            .read(mobileCardExportServiceProvider)
            .buildHtml(deckId: deckId, deckName: deckName, pwa: true),
        port: port,
        bindAddress: bindAddress == null
            ? null
            : InternetAddress.tryParse(bindAddress),
      );
      final info = await server.start();
      _server = server;
      state = MobileServerState(
        info: info,
        deckId: deckId,
        deckName: deckName,
        lanInterfaces: state.lanInterfaces,
      );
    } on Object catch (error) {
      state = MobileServerState(
        error: '$error',
        deckId: deckId,
        deckName: deckName,
        lanInterfaces: state.lanInterfaces,
      );
    }
  }

  /// Pulls fresh request counters from the running server.
  void refreshDiagnostics() {
    final server = _server;
    if (server == null) {
      return;
    }
    state = state.copyWith(stats: server.stats);
  }

  Future<void> stop() async {
    final server = _server;
    _server = null;
    state = MobileServerState(lanInterfaces: state.lanInterfaces);
    await server?.stop();
  }

  Future<void> _stopServer() async {
    final server = _server;
    _server = null;
    await server?.stop();
  }
}
