import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/config_registry.dart';
import 'prayer_service_pure_helpers.dart';

class DiyanetDailyTimings {
  final DateTime baseDate;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  const DiyanetDailyTimings({
    required this.baseDate,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });
}

class DiyanetPrayerTimesClient {
  static const String _r2BaseUrl = 'https://media.msklabs.org/prayer';
  static final Map<String, Map<String, List<String>>> _r2YearCache =
      <String, Map<String, List<String>>>{};

  Future<DiyanetDailyTimings?> fetchDaily({
    required String districtId,
    required String province,
    required String district,
    required DateTime date,
    required Duration timeout,
    required Map<String, String> headers,
    void Function(String message)? onLog,
  }) async {
    final config = ConfigRegistry.dataSources.diyanet;

    if (date.year >= 2027) {
      final r2Timings = await _tryFetchFromR2(
        districtId: districtId,
        date: date,
        timeout: timeout,
        config: config,
        onLog: onLog,
      );
      if (r2Timings != null) return r2Timings;
    }

    final uri = Uri.parse('${config.baseUrl}/api/prayer-times/$districtId/daily');

    try {
      final response = await http.get(uri, headers: headers).timeout(timeout);
      if (response.statusCode != 200) {
        onLog?.call('[Diyanet] prayer-times status=${response.statusCode}');
        return null;
      }
      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final data = payload['data'];
      Map<String, dynamic>? entry;
      if (data is List && data.isNotEmpty) {
        final first = data.first;
        if (first is Map<String, dynamic>) {
          entry = first;
        }
      } else if (data is Map<String, dynamic>) {
        entry = data;
      }
      if (entry == null) {
        onLog?.call('[Diyanet] empty payload');
        return null;
      }
      final times = entry['times'] as Map<String, dynamic>?;
      if (times == null) {
        onLog?.call('[Diyanet] times missing');
        return null;
      }

      final dateValue = entry['date'] as String?;
      final baseDate = DateTime.tryParse(dateValue ?? '')?.toLocal() ?? date;

      return _buildTimings(
        baseDate: baseDate,
        fajrRawStr: times['imsak'],
        sunriseRawStr: times['gunes'],
        dhuhrRawStr: times['ogle'],
        asrRawStr: times['ikindi'],
        maghribRawStr: times['aksam'],
        ishaRawStr: times['yatsi'],
        config: config,
        label: '$province/$district',
        onLog: onLog,
      );
    } catch (_) {
      return null;
    }
  }

  Future<DiyanetDailyTimings?> _tryFetchFromR2({
    required String districtId,
    required DateTime date,
    required Duration timeout,
    required DiyanetDataSourceConfig config,
    void Function(String message)? onLog,
  }) async {
    final cacheKey = '${date.year}/$districtId';
    var daysMap = _r2YearCache[cacheKey];
    if (daysMap == null) {
      try {
        final uri = Uri.parse(
          '$_r2BaseUrl/${date.year}/cities/$districtId.json',
        );
        final response = await http.get(uri).timeout(timeout);
        if (response.statusCode != 200) return null;
        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) return null;
        final rawDays = decoded['days'];
        if (rawDays is! List) return null;
        final parsed = <String, List<String>>{};
        for (final row in rawDays) {
          if (row is List && row.length >= 7) {
            final key = (row[0] ?? '').toString().trim();
            if (key.isNotEmpty) {
              parsed[key] = row.map((e) => (e ?? '').toString().trim()).toList();
            }
          }
        }
        if (parsed.isEmpty) return null;
        _r2YearCache[cacheKey] = parsed;
        daysMap = parsed;
      } catch (_) {
        return null;
      }
    }

    final dateKey =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    final row = daysMap[dateKey];
    if (row == null || row.length < 7) return null;

    final baseDate = DateTime(date.year, date.month, date.day);
    final timings = _buildTimings(
      baseDate: baseDate,
      fajrRawStr: row[1],
      sunriseRawStr: row[2],
      dhuhrRawStr: row[3],
      asrRawStr: row[4],
      maghribRawStr: row[5],
      ishaRawStr: row[6],
      config: config,
      label: 'r2:$cacheKey',
      onLog: onLog,
    );
    if (timings != null) {
      onLog?.call('[Diyanet:r2] hit $cacheKey $dateKey');
    }
    return timings;
  }

  DiyanetDailyTimings? _buildTimings({
    required DateTime baseDate,
    required Object? fajrRawStr,
    required Object? sunriseRawStr,
    required Object? dhuhrRawStr,
    required Object? asrRawStr,
    required Object? maghribRawStr,
    required Object? ishaRawStr,
    required DiyanetDataSourceConfig config,
    required String label,
    void Function(String message)? onLog,
  }) {
    final fajrRaw = parsePrayerClockTime(raw: fajrRawStr, baseDate: baseDate);
    final sunriseRaw = parsePrayerClockTime(raw: sunriseRawStr, baseDate: baseDate);
    final dhuhrRaw = parsePrayerClockTime(raw: dhuhrRawStr, baseDate: baseDate);
    final asrRaw = parsePrayerClockTime(raw: asrRawStr, baseDate: baseDate);
    final maghribRaw = parsePrayerClockTime(raw: maghribRawStr, baseDate: baseDate);
    final ishaRaw = parsePrayerClockTime(raw: ishaRawStr, baseDate: baseDate);
    final fajr = fajrRaw == null
        ? null
        : applyPrayerMinuteOffset(fajrRaw, config.minuteOffsets['imsak'] ?? 0);
    final sunrise = sunriseRaw == null
        ? null
        : applyPrayerMinuteOffset(
            sunriseRaw,
            config.minuteOffsets['gunes'] ?? 0,
          );
    final dhuhr = dhuhrRaw == null
        ? null
        : applyPrayerMinuteOffset(dhuhrRaw, config.minuteOffsets['ogle'] ?? 0);
    final asr = asrRaw == null
        ? null
        : applyPrayerMinuteOffset(asrRaw, config.minuteOffsets['ikindi'] ?? 0);
    final maghrib = maghribRaw == null
        ? null
        : applyPrayerMinuteOffset(
            maghribRaw,
            config.minuteOffsets['aksam'] ?? 0,
          );
    final isha = ishaRaw == null
        ? null
        : applyPrayerMinuteOffset(ishaRaw, config.minuteOffsets['yatsi'] ?? 0);
    if ([fajr, sunrise, dhuhr, asr, maghrib, isha].contains(null)) {
      onLog?.call('[Diyanet] missing times for $label');
      return null;
    }

    return DiyanetDailyTimings(
      baseDate: baseDate,
      fajr: fajr!,
      sunrise: sunrise!,
      dhuhr: dhuhr!,
      asr: asr!,
      maghrib: maghrib!,
      isha: isha!,
    );
  }
}
