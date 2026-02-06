class VpnTrafficStats {
  final int uploadSpeed;
  final int downloadSpeed;
  final int totalUpload;
  final int totalDownload;
  final int duration;

  VpnTrafficStats({
    required this.uploadSpeed,
    required this.downloadSpeed,
    required this.totalUpload,
    required this.totalDownload,
    required this.duration,
  });

  factory VpnTrafficStats.fromMap(Map<dynamic, dynamic> map) {
    return VpnTrafficStats(
      uploadSpeed: map['uploadSpeed'],
      downloadSpeed: map['downloadSpeed'],
      totalUpload: map['totalUpload'],
      totalDownload: map['totalDownload'],
      duration: map['duration'],
    );
  }

  /// 🕒 Returns duration in HH:mm:ss format
  String get formattedDuration {
    final d = Duration(seconds: duration);
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final h = twoDigits(d.inHours);
    final m = twoDigits(d.inMinutes.remainder(60));
    final s = twoDigits(d.inSeconds.remainder(60));
    return '$h:$m:$s';
  }
}
