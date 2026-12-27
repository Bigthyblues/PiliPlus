import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/http/video_access_lookup.dart';
import 'package:PiliPlus/utils/content_filter.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/widgets.dart';

/// Key by item identity so a delayed answer never updates another card.
class AccessBadge extends StatefulWidget {
  const AccessBadge({
    required super.key,
    required this.access,
    required this.bvid,
    this.onHidden,
    this.fallback,
  });

  final VideoAccess access;
  final String? bvid;
  final VoidCallback? onHidden;
  final Widget? fallback;

  @override
  State<AccessBadge> createState() => _AccessBadgeState();
}

class _AccessBadgeState extends State<AccessBadge> {
  late VideoAccess access;

  @override
  void initState() {
    super.initState();
    final bvid = widget.bvid;
    final known = VideoAccessLookup.cached(bvid);
    access = widget.access.merge(known);
    if (known == null &&
        access.label == null &&
        bvid != null &&
        bvid.startsWith('BV')) {
      VideoAccessLookup.resolve(bvid, () => mounted).then((detail) {
        if (!mounted || detail == null || detail.label == null) return;
        setState(() => access = access.merge(detail));
        _applyFilter();
      });
    } else if (access.label != null && widget.onHidden != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _applyFilter();
      });
    }
  }

  void _applyFilter() {
    if (widget.onHidden != null &&
        access.hiddenBy(
          hideClips: Pref.hidePgcClips,
          hideCharging: Pref.hideChargingVideos,
        )) {
      widget.onHidden!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = access.label;
    if (label == null) return widget.fallback ?? const SizedBox.shrink();
    return PBadge(
      text: label,
      top: 6,
      right: 6,
      textScaleFactor: 1,
      type: access.charging ? .error : .primary,
    );
  }
}
