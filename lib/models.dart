class WifiCredential {
  WifiCredential({
    required this.id,
    required this.ssid,
    required this.password,
    this.security = 'WPA2',
    this.category = 'Home',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String ssid;
  final String password;
  final String security;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'ssid': ssid,
        'password': password,
        'security': security,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory WifiCredential.fromJson(Map<String, dynamic> json) => WifiCredential(
        id: json['id'] as String? ?? '',
        ssid: json['ssid'] as String? ?? '',
        password: json['password'] as String? ?? '',
        security: json['security'] as String? ?? 'WPA2',
        category: json['category'] as String? ?? 'Home',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );

  WifiCredential copyWith({
    String? ssid,
    String? password,
    String? security,
    String? category,
  }) =>
      WifiCredential(
        id: id,
        ssid: ssid ?? this.ssid,
        password: password ?? this.password,
        security: security ?? this.security,
        category: category ?? this.category,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );
}

class SpeedResult {
  SpeedResult({
    required this.timestamp,
    required this.pingMs,
    required this.downloadMbps,
    required this.uploadMbps,
    required this.quality,
  });

  final DateTime timestamp;
  final double pingMs;
  final double downloadMbps;
  final double uploadMbps;
  final String quality;

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'pingMs': pingMs,
        'downloadMbps': downloadMbps,
        'uploadMbps': uploadMbps,
        'quality': quality,
      };

  factory SpeedResult.fromJson(Map<String, dynamic> json) => SpeedResult(
        timestamp:
            DateTime.tryParse(json['timestamp'] as String? ?? '') ??
                DateTime.now(),
        pingMs: (json['pingMs'] as num?)?.toDouble() ?? 0,
        downloadMbps: (json['downloadMbps'] as num?)?.toDouble() ?? 0,
        uploadMbps: (json['uploadMbps'] as num?)?.toDouble() ?? 0,
        quality: json['quality'] as String? ?? 'Unknown',
      );
}
