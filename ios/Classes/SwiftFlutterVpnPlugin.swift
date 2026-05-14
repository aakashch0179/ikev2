/**
 * Copyright (C) 2026 Orban
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Lesser General Public
 * License as published by the Free Software Foundation; either
 * version 2.1 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Lesser General Public License for more details.
 */

import Flutter
import UIKit

@available(iOS 9.0, *)
public class SwiftFlutterVpnPlugin: NSObject, FlutterPlugin {

   static var shared: SwiftFlutterVpnPlugin? = nil
 
  let trafficMonitor = TrafficMonitor()
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "flutter_vpn", binaryMessenger: registrar.messenger())
    let stateChannel = FlutterEventChannel(name: "flutter_vpn_states", binaryMessenger: registrar.messenger())
    let trafficChannel = FlutterEventChannel(name: "flutter_vpn_traffic", binaryMessenger: registrar.messenger())
   
    let instance = SwiftFlutterVpnPlugin()
    SwiftFlutterVpnPlugin.shared = instance // ✅ Set shared reference
    registrar.addMethodCallDelegate(instance, channel: channel)
    stateChannel.setStreamHandler((VPNStateHandler() as! FlutterStreamHandler & NSObjectProtocol))
    trafficChannel.setStreamHandler(TrafficStreamHandler(monitor: instance.trafficMonitor))
    channel.setMethodCallHandler {
      (call: FlutterMethodCall, result: FlutterResult) -> Void in
      if call.method == "connect" {
        let args = call.arguments! as! [NSString: NSString]
        let server = args["Server"]! as String
        VpnService.shared.connect(
          result: result,
          type: (args["Type"] as? String ?? "IKEv2"),
          server: server,
          username: args["Username"]! as String,
          password: args["Password"]! as String,
          remoteId: args["RemoteId"] as? String ?? server, // Default to server if not provided
          localId: args["LocalId"] as? String ?? server,   // Default to server if not provided
          secret: args["Secret"] as? String,
          description: args["Name"] as? String
        )
      } else if call.method == "reconnect" {
        VpnService.shared.reconnect(result: result)
      } else if call.method == "disconnect" {
        VpnService.shared.disconnect(result: result)
      } else if call.method == "getCurrentState" {
        VpnService.shared.getState(result: result)
      }
    }
  }
}
