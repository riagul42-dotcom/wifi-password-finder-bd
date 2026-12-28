class WifiQrPayload {
  const WifiQrPayload({
    required this.security,
    required this.ssid,
    required this.password,
    required this.hidden,
  });

  final String security;
  final String ssid;
  final String password;
  final bool hidden;
}

class WifiQrUtils {
  WifiQrUtils._();

  static String _escape(String value) => value
      .replaceAll(r'\', r'\\')
      .replaceAll(';', r'\;')
      .replaceAll(',', r'\,')
      .replaceAll(':', r'\:')
      .replaceAll('"', r'\"');

  static String _unescape(String value) {
    final buffer = StringBuffer();
    var escaped = false;
    for (final char in value.split('')) {
      if (escaped) {
        buffer.write(char);
        escaped = false;
      } else if (char == r'\') {
        escaped = true;
      } else {
        buffer.write(char);
      }
    }
    if (escaped) buffer.write(r'\');
    return buffer.toString();
  }

  static List<String> _splitUnescaped(String value) {
    final parts = <String>[];
    final current = StringBuffer();
    var escaped = false;
    for (final char in value.split('')) {
      if (escaped) {
        current.write(char);
        escaped = false;
      } else if (char == r'\') {
        current.write(char);
        escaped = true;
      } else if (char == ';') {
        parts.add(current.toString());
        current.clear();
      } else {
        current.write(char);
      }
    }
    parts.add(current.toString());
    return parts;
  }

  static String buildPayload({
    required String ssid,
    required String password,
    String security = 'WPA',
    bool hidden = false,
  }) {
    final type = security == 'nopass' ? 'nopass' : security;
    final hiddenValue = hidden ? 'true' : 'false';
    return 'WIFI:T:$type;S:${_escape(ssid)};P:${_escape(password)};H:$hiddenValue;;';
  }

  static WifiQrPayload? parsePayload(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.toUpperCase().startsWith('WIFI:')) return null;
    final body = trimmed.substring(5);
    final fields = <String, String>{};
    for (final part in _splitUnescaped(body)) {
      if (part.isEmpty) continue;
      final index = part.indexOf('=');
      if (index <= 0) continue;
      final key = part.substring(0, index).toUpperCase();
      fields[key] = _unescape(part.substring(index + 1));
    }
    final ssid = fields['S'];
    if (ssid == null || ssid.isEmpty) return null;
    final security = (fields['T'] ?? 'nopass').toUpperCase();
    return WifiQrPayload(
      security: security,
      ssid: ssid,
      password: fields['P'] ?? '',
      hidden: fields['H']?.toLowerCase() == 'true',
    );
  }

  static String securityLabel(String capabilities) {
    final value = capabilities.toUpperCase();
    if (value.contains('WPA3')) return 'WPA3';
    if (value.contains('WPA2') || value.contains('RSN')) return 'WPA2';
    if (value.contains('WPA')) return 'WPA';
    if (value.contains('WEP')) return 'WEP';
    if (value.contains('OWE')) return 'OWE';
    if (value.contains('PASSPOINT') || value.contains('HS20')) return 'Passpoint';
    return 'Open';
  }
}
