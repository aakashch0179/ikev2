/// Copyright (C) 2026 Orban
///
/// This library is free software; you can redistribute it and/or
/// modify it under the terms of the GNU Lesser General Public
/// License as published by the Free Software Foundation; either
/// version 2.1 of the License, or (at your option) any later version.
///
/// This library is distributed in the hope that it will be useful,
/// but WITHOUT ANY WARRANTY; without even the implied warranty of
/// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
/// Lesser General Public License for more details.
import 'flutter_vpn_platform_interface.dart';
import 'state.dart';
import 'vpn_traffic_stats.dart';

class IkeV2 {
  /// Receive state change from VPN service.
  ///
  /// Can only be listened once. If have more than one subscription, only the
  /// last subscription can receive events.
  static Stream<IkeV2State> get onStateChanged =>
      IkeV2Platform.instance.onStateChanged;

  /// Receive traffic stats from VPN service. (Android only)
  ///
  /// This will stream download/upload speeds, totals, and duration.
  static Stream<VpnTrafficStats> get onTrafficChanged =>
      IkeV2Platform.instance.onTrafficChanged;

  /// Manually start traffic monitoring (e.g. after app relaunch).
  static Future<void> startTrafficMonitor() =>
      IkeV2Platform.instance.startTrafficMonitor();

  /// Get current state.
  static Future<IkeV2State> get currentState =>
      IkeV2Platform.instance.currentState;

  /// Get current error state from `VpnStateService`. (Android only)
  /// When [IkeV2State.error] is received, details of error can be
  /// inspected by [CharonErrorState]. Returns [null] on non-android platform.
  static Future<CharonErrorState?> get charonErrorState =>
      IkeV2Platform.instance.charonErrorState;

  /// Prepare for vpn connection. (Android only)
  ///
  /// For first connection it will show a dialog to ask for permission.
  /// When your connection was interrupted by another VPN connection,
  /// you should prepare again before reconnect.
  static Future<bool> prepare() => IkeV2Platform.instance.prepare();

  /// Check if vpn connection has been prepared. (Android only)
  static Future<bool> get prepared => IkeV2Platform.instance.prepared;

  /// Disconnect and stop VPN service.
  static Future<void> disconnect() => IkeV2Platform.instance.disconnect();

  /// Connect to VPN. (IKEv2-EAP)
  ///
  /// This will create a background VPN service.
  /// MTU is only available on android.
  static Future<void> connectIkev2EAP({
    required String server,
    required String username,
    required String password,
    String? name,
    int? mtu,
    int? port,
    String? remoteId,
    String? localId,
    bool disableCertValidation = false,
  }) =>
      IkeV2Platform.instance.connectIkev2EAP(
        server: server,
        username: username,
        password: password,
        name: name,
        mtu: mtu,
        port: port,
      );

  /// Connect to VPN. (IKEv2-PSK)
  ///
  /// This will create a background VPN service.
  /// MTU is only available on ios.
  static Future<void> connectIkev2Psk({
    required String server,
    required String username,
    required String password,
    required String remoteId,
    required String localId,
    String? name,
    int? mtu,
    int? port,
  }) =>
      IkeV2Platform.instance.connectIkev2Psk(
        server: server,
        username: username,
        password: password,
        remoteId: remoteId,
        localId: localId,
        name: name,
        mtu: mtu,
        port: port,
      );

  /// Connect to VPN. (IPSec)
  ///
  /// This will create a background VPN service.
  /// Android implementation is not available.
  static Future<void> connectIPSec({
    required String server,
    required String username,
    required String password,
    required String secret,
    String? name,
    int? mtu,
    int? port,
  }) async =>
      IkeV2Platform.instance.connectIPSec(
        server: server,
        username: username,
        password: password,
        secret: secret,
        name: name,
        mtu: mtu,
        port: port,
      );
}
