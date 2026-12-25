import 'dart:io';

/// Adapters that rarely lead to a device on the same Wi-Fi. They are tried
/// last rather than ignored, because names differ between machines.
final _virtualAdapter = RegExp(
  r'vethernet|virtual|vmware|vbox|wsl|hyper-v|docker|loopback|bluetooth|'
  r'vpn|tailscale|zerotier|wireguard|nordlynx|openvpn|'
  r'^(tun|tap|ppp|wg|utun|br-|veth|rmnet|ccmni|dummy|p2p)',
  caseSensitive: false,
);

int _rank(String adapter, String address) {
  var rank = _virtualAdapter.hasMatch(adapter) ? 10 : 0;
  if (address.startsWith('192.168.')) return rank;
  if (address.startsWith('10.')) return rank + 1;
  final parts = address.split('.');
  final second = parts.length == 4 ? int.tryParse(parts[1]) : null;
  if (parts.first == '172' && second != null && second >= 16 && second < 32) {
    return rank + 2;
  }
  return rank + 3;
}

/// Orders usable IPv4 addresses with the likeliest Wi-Fi/Ethernet one first.
List<String> rankLocalAddresses(
  Iterable<({String adapter, String address})> found,
) {
  final usable =
      found
          .where(
            (item) =>
                !item.address.startsWith('127.') &&
                !item.address.startsWith('169.254.'),
          )
          .toList()
        ..sort((a, b) {
          final order = _rank(
            a.adapter,
            a.address,
          ).compareTo(_rank(b.adapter, b.address));
          return order != 0 ? order : a.address.compareTo(b.address);
        });
  return {for (final item in usable) item.address}.toList();
}

Future<List<String>> localIpv4Addresses() async => rankLocalAddresses([
  for (final interface in await NetworkInterface.list(
    type: InternetAddressType.IPv4,
    includeLoopback: false,
  ))
    for (final address in interface.addresses)
      (adapter: interface.name, address: address.address),
]);

/// The limited broadcast leaves Windows through one adapter only, which may be
/// a VPN. Home networks are almost always /24, so announce to each of those too.
List<String> discoveryTargets(Iterable<String> localAddresses) => {
  '255.255.255.255',
  for (final address in localAddresses)
    '${address.substring(0, address.lastIndexOf('.'))}.255',
}.toList();
