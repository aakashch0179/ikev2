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
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'flutter_vpn_method_channel.dart';
import 'state.dart';
import 'vpn_traffic_stats.dart';

abstract class IkeV2Platform extends PlatformInterface {
  /// Constructs a IkeV2Platform.
  IkeV2Platform() : super(token: _token);

  static final Object _token = Object();

  static IkeV2Platform _instance = MethodChannelFlutterVpn();

  /// The default instance of [IkeV2Platform] to use.
  ///
  /// Defaults to [MethodChannelFlutterVpn].
  static IkeV2Platform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [IkeV2Platform] when
  /// they register themselves.
  static set instance(IkeV2Platform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Receive state change from VPN service.
  ///
  /// Can only be listened once. If have more than one subscription, only the
  /// last subscription can receive events.
  Stream<IkeV2State> get onStateChanged => throw UnimplementedError();

  /// Get current state.
  Future<IkeV2State> get currentState async => throw UnimplementedError();

  /// Get current error state from `VpnStateService`. (Android only)
  /// When [IkeV2State.error] is received, details of error can be
  /// inspected by [CharonErrorState]. Returns [null] on non-android platform.
  Future<CharonErrorState?> get charonErrorState async =>
      throw UnimplementedError();

  /// Receive traffic stats from VPN service (Android only).
  ///
  /// Only supported on Android. Will be empty stream on iOS.
  Stream<VpnTrafficStats> get onTrafficChanged => throw UnimplementedError();

  /// Start monitoring VPN traffic (Android only).
  ///
  /// Manually trigger traffic monitoring (e.g. on app resume or reboot).
  Future<void> startTrafficMonitor() async => throw UnimplementedError();

  /// Prepare for vpn connection. (Android only)
  ///
  /// For first connection it will show a dialog to ask for permission.
  /// When your connection was interrupted by another VPN connection,
  /// you should prepare again before reconnect.
  Future<bool> prepare() async => throw UnimplementedError();

  /// Check if vpn connection has been prepared. (Android only)
  Future<bool> get prepared async => throw UnimplementedError();

  /// Disconnect and stop VPN service.
  Future<void> disconnect() async => throw UnimplementedError();

  /// Connect to VPN. (IKEv2-EAP)
  ///
  /// This will create a background VPN service.
  /// MTU is only available on android.
  Future<void> connectIkev2EAP({
    required String server,
    required String username,
    required String password,
    String? name,
    int? mtu,
    int? port,
    String? remoteId,
    String? localId,
    bool disableCertValidation = false,
  }) async =>
      throw UnimplementedError();

  /// Connect to VPN. (IKEv2-PSK)
  ///
  /// This will create a background VPN service.
  /// MTU is only available on ios.
  Future<void> connectIkev2Psk({
    required String server,
    required String username,
    required String password,
    required String remoteId,
    required String localId,
    String? name,
    int? mtu,
    int? port,
  }) async =>
      throw UnimplementedError();

  /// Connect to VPN. (IPSec)
  ///
  /// This will create a background VPN service.
  /// Android implementation is not available.
  Future<void> connectIPSec({
    required String server,
    required String username,
    required String password,
    required String secret,
    String? name,
    int? mtu,
    int? port,
  }) async =>
      throw UnimplementedError();
}
