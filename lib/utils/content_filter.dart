class VideoAccess {
  const VideoAccess({this.clip = false, this.charging = false});

  final bool clip;
  final bool charging;

  String? get label =>
      clip ? (charging ? '切片 · 充电专属' : '切片') : (charging ? '充电专属' : null);

  bool hiddenBy({required bool hideClips, required bool hideCharging}) =>
      (hideClips && clip) || (hideCharging && charging);

  VideoAccess merge(VideoAccess? other) => other == null
      ? this
      : VideoAccess(
          clip: clip || other.clip,
          charging: charging || other.charging,
        );

  factory VideoAccess.fromJson(Map<String, dynamic> json) {
    final history = json['history'];
    // Native PGC history and recommendation cards are full episodes.
    final nativePgc =
        (history is Map && history['business'] == 'pgc') ||
        const {
          'bangumi',
          'pgc',
          'ogv',
        }.contains(json['card_goto'] ?? json['goto']);
    var access = VideoAccess(
      clip: !nativePgc && ContentFilter.isClip(json),
      charging: ContentFilter.isCharging(json),
    );
    for (final key in const [
      'history',
      'archive',
      'rights',
      'player_args',
      'args',
    ]) {
      if (json[key] case final Map<String, dynamic> metadata) {
        access = access.merge(
          VideoAccess(
            clip: !nativePgc && ContentFilter.isClip(metadata),
            charging: ContentFilter.isCharging(metadata),
          ),
        );
      }
    }
    return access;
  }
}

abstract final class ContentFilter {
  static const _badgeKeys = {
    'badge',
    'badge_text',
    'cover_badge',
    'cover_badge_style',
    'cover_right_text',
    'business_info',
    'rcmd_reason',
    'badgepay',
    'badges',
    'badge_info',
    'pgc_label',
    'cover_badge_style_2',
    'top_rcmd_reason',
  };

  static String? _badgeText(Object? value) {
    if (value is String) return value;
    if (value is Map) {
      for (final key in const ['text', 'content']) {
        final text = _badgeText(value[key]);
        if (text?.isNotEmpty == true) return text;
      }
    }
    if (value is List) {
      for (final item in value) {
        final text = _badgeText(item);
        if (text?.isNotEmpty == true) return text;
      }
    }
    return null;
  }

  static String? badgeText(Map<String, dynamic> json) {
    for (final key in _badgeKeys) {
      final text = _badgeText(json[key]);
      if (text?.isNotEmpty == true) return text;
    }
    return null;
  }

  static bool isCharging(Map<String, dynamic> json) {
    if (json['charging_pay'] case final Map chargingPay) {
      if (chargingPay['level'] != null) return true;
    }
    if (_isEnabled(json['is_charging_pay']) ||
        _isEnabled(json['is_charge_video']) ||
        _isEnabled(json['is_charging_arc']) ||
        _isEnabled(json['is_upower_exclusive']) ||
        _isEnabled(json['elec_arc_type'])) {
      return true;
    }
    return _matchingBadge(
          json,
          (text) => text.contains('充电专属') || text.contains('充电专享'),
        ) !=
        null;
  }

  static final _pgcPath = RegExp(
    r'^/(?:bangumi/(?:play|media)|pgc/(?:play|season))/',
    caseSensitive: false,
  );

  static bool _pgcTarget(Object? value) {
    if (value is! String || value.isEmpty) return false;
    final uri = Uri.tryParse(value);
    if (uri == null) return false;
    if (uri.scheme == 'bilibili') {
      return const {'bangumi', 'pgc', 'ogv'}.contains(uri.host);
    }
    if (uri.host.isNotEmpty &&
        uri.host != 'bilibili.com' &&
        !uri.host.endsWith('.bilibili.com'))
      return false;
    return _pgcPath.hasMatch(uri.path) ||
        (uri.host == 'bangumi.bilibili.com' && uri.path.startsWith('/anime/'));
  }

  static bool isClip(Map<String, dynamic> json) =>
      _isEnabled(json['is_pgc']) ||
      _isEnabled(json['is_ogv']) ||
      _isEnabled(json['is_pgc_redirect']) ||
      (json['business'] == 'archive' &&
          (int.tryParse('${json['epid']}') ?? 0) > 0) ||
      const [
        'redirect_url',
        'jump_url',
        'arcurl',
        'uri',
        'url',
      ].any((key) => _pgcTarget(json[key]));

  static String? paidLabel(Map<String, dynamic> json) {
    final pgcLabel = json['pgc_label'];
    if (pgcLabel is String && _isPaidLabel(pgcLabel)) return pgcLabel;
    if (_isEnabled(json['is_pay'])) return '付费';
    return _matchingBadge(json, _isPaidLabel);
  }

  static bool isPaid(Map<String, dynamic> json) => paidLabel(json) != null;

  static bool _isPaidLabel(String label) =>
      const ['付费', '会员', '大会员', '专享'].any(label.contains);

  static bool _isEnabled(Object? value) =>
      value == true || value == 1 || value == '1';

  static String? _matchingBadge(
    Map<String, dynamic> json,
    bool Function(String) test,
  ) {
    String? visit(Object? value) {
      if (value is String) return test(value) ? value : null;
      if (value is Map) {
        for (final entry in value.entries) {
          final match = visit(entry.value);
          if (match != null) return match;
        }
      }
      if (value is List) {
        for (final item in value) {
          final match = visit(item);
          if (match != null) return match;
        }
      }
      return null;
    }

    for (final key in _badgeKeys) {
      final match = visit(json[key]);
      if (match != null) return match;
    }
    return null;
  }
}
