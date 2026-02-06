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
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ikev2/state.dart';
import 'package:ikev2/vpn_traffic_stats.dart';

import 'flutter_vpn_platform_interface.dart';

/// An implementation of [IkeV2Platform] that uses method channels.
class MethodChannelFlutterVpn extends IkeV2Platform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('flutter_vpn');

  /// The method channel used to receive state change event.
  @visibleForTesting
  final eventChannel = const EventChannel('flutter_vpn_states');

  @visibleForTesting
  final EventChannel trafficChannel = const EventChannel('flutter_vpn_traffic');

  /// Receive state change from VPN service.
  ///
  /// Can only be listened once. If have more than one subscription, only the
  /// last subscription can receive events.
  @override
  Stream<IkeV2State> get onStateChanged =>
      eventChannel.receiveBroadcastStream().map((e) => IkeV2State.values[e]);

  /// Get current state.
  @override
  Future<IkeV2State> get currentState async {
    final state = await methodChannel.invokeMethod<int>('getCurrentState');
    assert(state != null, 'Received a null state from `getCurrentState` call.');
    return IkeV2State.values[state!];
  }

  /// Stream for VPN traffic statistics (Android only).
  Stream<VpnTrafficStats>? _trafficStream;

  /// Get current error state from `VpnStateService`. (Android only)
  /// When [IkeV2State.error] is received, details of error can be
  /// inspected by [CharonErrorState]. Returns [null] on non-android platform.
  @override
  Future<CharonErrorState?> get charonErrorState async {
    if (!Platform.isAndroid) return null;
    var state = await methodChannel.invokeMethod<int>('getCharonErrorState');
    assert(
      state != null,
      'Received a null state from `getCharonErrorState` call.',
    );
    return CharonErrorState.values[state!];
  }

  /// Prepare for vpn connection. (Android only)
  ///
  /// For first connection it will show a dialog to ask for permission.
  /// When your connection was interrupted by another VPN connection,
  /// you should prepare again before reconnect.
  @override
  Future<bool> prepare() async {
    if (!Platform.isAndroid) return true;
    return (await methodChannel.invokeMethod<bool>('prepare'))!;
  }

  /// Check if vpn connection has been prepared. (Android only)
  @override
  Future<bool> get prepared async {
    if (!Platform.isAndroid) return true;
    return (await methodChannel.invokeMethod<bool>('prepared'))!;
  }

  /// Start traffic monitoring manually (e.g. on app restart).
  @override
  Future<void> startTrafficMonitor() async {
    // if (!Platform.isAndroid) return;
    await methodChannel.invokeMethod('startTrafficMonitor');
  }

  /// Get traffic stats (Android only).
  @override
  Stream<VpnTrafficStats> get onTrafficChanged {
    // if (!Platform.isAndroid) {
    //   return const Stream.empty();
    // }
    _trafficStream ??= trafficChannel
        .receiveBroadcastStream()
        .map((event) => VpnTrafficStats.fromMap(event));
    return _trafficStream!;
  }

  /// Disconnect and stop VPN service.
  @override
  Future<void> disconnect() async {
    await methodChannel.invokeMethod('disconnect');
  }

  /// Connect to VPN. (IKEv2-EAP)
  ///
  /// This will create a background VPN service.
  /// MTU is only available on android.
  @override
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
      await methodChannel.invokeMethod('connect', {
        'Type': 'IKEv2',
        'Server': server,
        'Username': username,
        'Password': password,
        'Secret': '',
        'Name': name ?? server,
        if (mtu != null) 'mtu': mtu,
        if (port != null) 'port': port,
        if (remoteId != null) 'RemoteId': remoteId,
        if (localId != null) 'LocalId': localId,
        // Since we are adding logic to support disabling certificate validation, we'll pass a flag.
        // However, the native Android code currently doesn't check this flag directly in the initial connect arguments
        // unless we modify CharonVpnService/VpnProfile to respect it.
        // NOTE: The user's logs indicate "no trusted RSA public key found".
        // Disabling cert validation usually means setting flags in VpnProfile.
        // For now, let's pass it. I will need to update the Kotlin side to read this.
        'DisableCertValidation': disableCertValidation,
      });

  /// Connect to VPN. (IKEv2-PSK)
  ///
  /// This will create a background VPN service.
  /// MTU is only available on android.
  @override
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
      await methodChannel.invokeMethod('connect', {
        'Type': 'IKEv2Psk',
        'Server': server,
        'Username': username,
        'Password': password,
        'RemoteId': remoteId,
        'LocalId': localId,
        'Secret': '',
        'Name': name ?? server,
        if (mtu != null) 'mtu': mtu,
        if (port != null) 'port': port,
      });

  /// Connect to VPN. (IPSec)
  ///
  /// This will create a background VPN service.
  /// Android implementation is not available.
  @override
  Future<void> connectIPSec({
    required String server,
    required String username,
    required String password,
    required String secret,
    String? name,
    int? mtu,
    int? port,
  }) async =>
      await methodChannel.invokeMethod('connect', {
        'Type': 'IPSec',
        'Server': server,
        'Username': username,
        'Password': password,
        'Secret': secret,
        'Name': name ?? server,
        if (mtu != null) 'mtu': mtu,
        if (port != null) 'port': port,
      });
}
