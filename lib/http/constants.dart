abstract final class HttpString {
  static const String baseUrl = 'https://www.bilibili.com';
  static const String apiBaseUrl = 'https://api.bilibili.com';
  static const String tUrl = 'https://api.vc.bilibili.com';
  static const String appBaseUrl = 'https://app.bilibili.com';
  static const String liveBaseUrl = 'https://api.live.bilibili.com';
  static const String liveTraceBaseUrl = 'https://live-trace.bilibili.com';
  static const String liveUrl = 'https://live.bilibili.com';
  static const String passBaseUrl = 'https://passport.bilibili.com';
  static const String messageBaseUrl = 'https://message.bilibili.com';
  static const String dynamicShareBaseUrl = 'https://t.bilibili.com';
  static const String opusBaseUrl = 'https://www.bilibili.com/opus';
  static const String spaceBaseUrl = 'https://space.bilibili.com';
  static const String accountBaseUrl = 'https://account.bilibili.com';
  static const String mallBaseUrl = 'https://mall.bilibili.com';

  // Listed at https://nkbe.top/bilisponsorblock/servers.v4.json.
  static const String sponsorBlockBaseUrl = 'https://bsb.958008.xyz';

  static String resolveSponsorBlockServer(String? value) {
    final address = value?.trim().replaceFirst(RegExp(r'/+$'), '') ?? '';
    return switch (address.toLowerCase()) {
      '' ||
      'https://www.bsbsb.top' ||
      'https://bsbsb.top' ||
      'http://www.bsbsb.top' ||
      'http://bsbsb.top' => sponsorBlockBaseUrl,
      _ => address,
    };
  }
}
