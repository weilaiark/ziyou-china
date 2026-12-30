// geodata.dart 的纯 Dart 部分（不依赖 Flutter，方便自测）：哪些地理数据文件
// 需要下载。
import 'boot_config.dart';

/// geox-url key -> file name in the core's home directory
/// (FlClash lib/common/constant.dart: MMDB / GEOSITE / ASN).
const geoFileNames = {
  'mmdb': 'GEOIP.metadb',
  'geosite': 'GEOSITE.dat',
  'asn': 'ASN.mmdb',
};

/// Pure decision logic (unit-tested): which files need downloading.
class GeoPlan {
  GeoPlan._();

  /// Whether to look at the files now: when [force], when nothing was
  /// checked successfully yet ([lastCheck] null — also after a failed run),
  /// when the signed version changed, or when [interval] has passed.
  static bool shouldCheck({
    required BootGeo geo,
    required DateTime? lastCheck,
    required String lastVersion,
    required DateTime now,
    Duration interval = const Duration(days: 7),
    bool force = false,
  }) =>
      force ||
      lastCheck == null ||
      geo.version != lastVersion ||
      now.difference(lastCheck) >= interval;

  /// Keys whose local file is missing or differs from the signed hash.
  /// [local]: key -> SHA-256 of the file on disk (null = missing).
  static List<String> filesToFetch(BootGeo geo, Map<String, String?> local) => [
    for (final e in geo.files.entries)
      if (geoFileNames.containsKey(e.key) && local[e.key] != e.value.sha256)
        e.key,
  ];
}
