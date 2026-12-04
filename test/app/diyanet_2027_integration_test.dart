import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mhaydinamaza/app/diyanet_local_prayer_times_repository.dart';
import 'package:mhaydinamaza/app/diyanet_prayer_times_client.dart';
import 'package:mhaydinamaza/app/location_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('TR 2027 local asset bundle returns valid timings', () async {
    final repo = DiyanetLocalPrayerTimesRepository();
    final location = LocationData(
      countryId: '2',
      countryName: 'TÜRKİYE',
      stateId: '500',
      province: 'ADANA',
      districtId: '9146',
      district: 'ADANA',
      latitude: '37.0',
      longitude: '35.3213',
      timeZoneName: 'Europe/Istanbul',
    );
    final timings = await repo.readDaily(
      location: location,
      date: DateTime(2027, 1, 1),
    );
    expect(timings, isNotNull);
    expect(timings!.fajr.year, 2027);
    expect(timings.isha.isAfter(timings.maghrib), isTrue);
  });

  test('Remote R2 serves 2027 timings for both TR and Foreign', () async {
    final prevOverrides = HttpOverrides.current;
    HttpOverrides.global = null;
    try {
      final client = DiyanetPrayerTimesClient();
      final tr = await client.fetchDaily(
        districtId: '9146',
        province: 'ADANA',
        district: 'ADANA',
        date: DateTime(2027, 1, 1),
        timeout: const Duration(seconds: 10),
        headers: const <String, String>{},
      );
      expect(tr, isNotNull);
      expect(tr!.fajr.year, 2027);

      final foreign = await client.fetchDaily(
        districtId: '10989',
        province: 'SCHLESWIG HOLSTEIN',
        district: 'ELMSHORN',
        date: DateTime(2027, 1, 1),
        timeout: const Duration(seconds: 10),
        headers: const <String, String>{},
      );
      expect(foreign, isNotNull);
      expect(foreign!.fajr.year, 2027);
    } finally {
      HttpOverrides.global = prevOverrides;
    }
  });
}
