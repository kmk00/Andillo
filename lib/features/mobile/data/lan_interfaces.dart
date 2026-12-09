import 'dart:io';

/// Physical network interface kind used to label phone links.
enum LanInterfaceKind { wifi, ethernet, other }

/// One IPv4 address that a phone on the same network could reach.
class LanAddress {
  const LanAddress({
    required this.interfaceName,
    required this.address,
    required this.kind,
    this.isRecommended = false,
  });

  /// OS interface name, e.g. `wlp2s0`, `enp3s0` or `Ethernet 2`.
  final String interfaceName;

  /// IPv4 address in dotted notation.
  final String address;

  final LanInterfaceKind kind;

  /// True for the single best candidate to show first.
  final bool isRecommended;

  /// Human label such as `Wi-Fi · 192.168.1.110`.
  String get label => '${_kindLabel(kind, interfaceName)} · $address';

  LanAddress copyWith({bool? isRecommended}) {
    return LanAddress(
      interfaceName: interfaceName,
      address: address,
      kind: kind,
      isRecommended: isRecommended ?? this.isRecommended,
    );
  }

  @override
  String toString() => 'LanAddress($interfaceName, $address, $kind)';

  static String _kindLabel(LanInterfaceKind kind, String interfaceName) {
    return switch (kind) {
      LanInterfaceKind.wifi => 'Wi-Fi',
      LanInterfaceKind.ethernet => 'Ethernet',
      LanInterfaceKind.other => interfaceName,
    };
  }
}

/// A raw interface/address pair before filtering.
class LanInterfaceCandidate {
  const LanInterfaceCandidate({required this.name, required this.address});

  final String name;
  final String address;
}

/// Finds phone-reachable IPv4 addresses and hides loopback/virtual ones.
///
/// The discovery deliberately ignores Docker bridges, veth pairs, VPN tunnels
/// and link-local addresses: a phone can never reach those, and showing them
/// makes users copy the wrong link.
class LanInterfaceDiscovery {
  const LanInterfaceDiscovery();

  static const _virtualPrefixes = <String>[
    'lo',
    'docker',
    'br-',
    'veth',
    'virbr',
    'vmnet',
    'vboxnet',
    'tun',
    'tap',
    'wg',
    'tailscale',
    'zt',
    'utun',
    'ppp',
    'hyper-v',
    'loopback',
    'bridge',
    'virbr',
  ];

  /// Discovers interfaces from the operating system.
  static Future<List<LanAddress>> discover({
    Future<List<NetworkInterface>> Function()? list,
  }) async {
    try {
      final interfaces =
          await (list ??
              () => NetworkInterface.list(type: InternetAddressType.IPv4))();
      return candidates([
        for (final interface in interfaces)
          for (final address in interface.addresses)
            LanInterfaceCandidate(
              name: interface.name,
              address: address.address,
            ),
      ]);
    } on Object {
      return const [];
    }
  }

  /// Filters and ranks candidates, marking the best one as recommended.
  static List<LanAddress> candidates(Iterable<LanInterfaceCandidate> entries) {
    final seen = <String>{};
    final usable = <LanAddress>[];
    for (final entry in entries) {
      final address = entry.address;
      if (!_isUsableIPv4(address) || _isVirtualInterface(entry.name)) {
        continue;
      }
      if (!seen.add(address)) {
        continue;
      }
      usable.add(
        LanAddress(
          interfaceName: entry.name,
          address: address,
          kind: _kindFor(entry.name),
        ),
      );
    }
    usable.sort(_compare);
    return [
      for (var index = 0; index < usable.length; index++)
        usable[index].copyWith(isRecommended: index == 0),
    ];
  }

  /// True when two IPv4 addresses share the same `/24` subnet.
  ///
  /// Home routers commonly expose Ethernet and Wi-Fi addresses such as
  /// `192.168.1.109` and `192.168.1.110`; the phone can only reach one of the
  /// two physical links even though both look equally valid.
  static bool sharesSubnet24(String left, String right) {
    final leftParts = left.split('.');
    final rightParts = right.split('.');
    if (leftParts.length != 4 || rightParts.length != 4) {
      return false;
    }
    if (leftParts.any((part) => int.tryParse(part) == null) ||
        rightParts.any((part) => int.tryParse(part) == null)) {
      return false;
    }
    return leftParts[0] == rightParts[0] &&
        leftParts[1] == rightParts[1] &&
        leftParts[2] == rightParts[2];
  }

  static bool _isUsableIPv4(String value) {
    final address = InternetAddress.tryParse(value);
    if (address == null || address.type != InternetAddressType.IPv4) {
      return false;
    }
    final parts = value.split('.').map(int.tryParse).toList();
    if (parts.length != 4 || parts.any((part) => part == null)) {
      return false;
    }
    final first = parts[0]!;
    final second = parts[1]!;
    if (first == 0 || first == 127) {
      return false;
    }
    // Link-local (APIPA) and multicast/reserved ranges.
    if (first == 169 && second == 254) {
      return false;
    }
    if (first >= 224) {
      return false;
    }
    // Tailscale and other carrier-grade NAT ranges are never the home LAN.
    if (first == 100 && second >= 64 && second <= 127) {
      return false;
    }
    return true;
  }

  static bool _isVirtualInterface(String name) {
    final normalized = name.trim().toLowerCase();
    if (normalized.isEmpty) {
      return false;
    }
    return _virtualPrefixes.any(normalized.startsWith);
  }

  static LanInterfaceKind _kindFor(String name) {
    final normalized = name.trim().toLowerCase();
    if (normalized.startsWith('wl') ||
        normalized.contains('wi-fi') ||
        normalized.contains('wifi') ||
        normalized.contains('wireless')) {
      return LanInterfaceKind.wifi;
    }
    if (normalized.startsWith('en') ||
        normalized.startsWith('eth') ||
        normalized.contains('ethernet') ||
        normalized.contains('local area connection')) {
      return LanInterfaceKind.ethernet;
    }
    return LanInterfaceKind.other;
  }

  static int _compare(LanAddress left, LanAddress right) {
    final byRange = _rangeRank(left.address)
        .compareTo(_rangeRank(right.address));
    if (byRange != 0) {
      return byRange;
    }
    final byKind = _kindRank(left.kind).compareTo(_kindRank(right.kind));
    if (byKind != 0) {
      return byKind;
    }
    return left.address.compareTo(right.address);
  }

  /// Prefer common home/office LAN ranges over VPN/other private ranges.
  static int _rangeRank(String address) {
    if (address.startsWith('192.168.')) {
      return 0;
    }
    if (address.startsWith('10.')) {
      return 1;
    }
    final parts = address.split('.');
    final second = parts.length > 1 ? int.tryParse(parts[1]) : null;
    if (parts.first == '172' &&
        second != null &&
        second >= 16 &&
        second <= 31) {
      return 2;
    }
    return 3;
  }

  /// Phones are most often on Wi-Fi, so prefer a Wi-Fi interface on ties.
  static int _kindRank(LanInterfaceKind kind) {
    return switch (kind) {
      LanInterfaceKind.wifi => 0,
      LanInterfaceKind.ethernet => 1,
      LanInterfaceKind.other => 2,
    };
  }
}
