import Flutter

class TrafficStreamHandler: NSObject, FlutterStreamHandler {
    private var monitor: TrafficMonitor

    init(monitor: TrafficMonitor) {
        self.monitor = monitor
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        monitor.onStatsUpdate = { upload, download, uploadSpeed, downloadSpeed in
            events([
               "totalUpload": upload,
  "totalDownload": download,
  "uploadSpeed": uploadSpeed,
  "downloadSpeed": downloadSpeed,
 "duration": Int(Date().timeIntervalSince1970 - self.monitor.startTime) 
            ])
        }
        monitor.startMonitoring()
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        monitor.stopMonitoring()
        return nil
    }
}
