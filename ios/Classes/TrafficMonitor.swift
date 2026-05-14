import Foundation
import Network

class TrafficMonitor {
    private var timer: Timer?
    private var prevSent: UInt64 = 0
    private var prevReceived: UInt64 = 0

    var startTime: TimeInterval = 0 // ✅ Add this line

    var onStatsUpdate: ((_ upload: UInt64, _ download: UInt64, _ uploadSpeed: UInt64, _ downloadSpeed: UInt64) -> Void)?

    func startMonitoring() {
        stopMonitoring()
        
        
    if UserDefaults.standard.double(forKey: "vpn_start_time") == 0 {
        startTime = Date().timeIntervalSince1970
        UserDefaults.standard.set(startTime, forKey: "vpn_start_time")
    } else {
        startTime = UserDefaults.standard.double(forKey: "vpn_start_time")
    }
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.readTrafficStats()
        }
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
        UserDefaults.standard.removeObject(forKey: "vpn_start_time")
    }

    private func readTrafficStats() {
        var ifaddr: UnsafeMutablePointer<ifaddrs>? = nil
        var sent: UInt64 = 0
        var received: UInt64 = 0

        if getifaddrs(&ifaddr) == 0 {
            var ptr = ifaddr
            while ptr != nil {
                let flags = Int32(ptr!.pointee.ifa_flags)
                let name = String(cString: ptr!.pointee.ifa_name)

                if flags & IFF_UP == IFF_UP,
                   (name.contains("utun") || name.contains("ipsec")) {
                    if let data = ptr!.pointee.ifa_data?.assumingMemoryBound(to: if_data.self).pointee {
                        sent += UInt64(data.ifi_obytes)
                        received += UInt64(data.ifi_ibytes)
                    }
                }

                ptr = ptr!.pointee.ifa_next
            }
            freeifaddrs(ifaddr)
        }

         // ✅ If first run after reconnect, preserve existing time
    if startTime == 0 && (sent > 0 || received > 0) {
        startTime = Date().timeIntervalSince1970
    }

        let uploadSpeed = sent > prevSent ? sent - prevSent : 0
        let downloadSpeed = received > prevReceived ? received - prevReceived : 0

        prevSent = sent
        prevReceived = received

        onStatsUpdate?(sent, received, uploadSpeed, downloadSpeed)
    }
}
