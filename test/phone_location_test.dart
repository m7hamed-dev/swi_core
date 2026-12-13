import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:swi_core/swi_core.dart';

/// Finding the phone: each way it can fail has its own answer, and none of
/// them leaves the app waiting.
void main() {
  late _Phone phone;
  setUp(() => GeolocatorPlatform.instance = phone = _Phone());
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  Matcher missing(LocationIssue issue) => isA<LocationMissing>().having((l) => l.issue, 'issue', issue);

  test('allowed: the position', () async {
    final found = await PhoneLocation.find() as LocationFound;
    expect((found.latitude, found.longitude), (24.7, 46.6));
    expect(phone.asked, 0);
  });

  test('not asked yet: asks, then finds it', () async {
    phone
      ..permission = LocationPermission.denied
      ..answer = LocationPermission.whileInUse;
    expect(await PhoneLocation.find(), isA<LocationFound>());
    expect(phone.asked, 1);
  });

  test('refused, and refused for good', () async {
    phone
      ..permission = LocationPermission.denied
      ..answer = LocationPermission.denied;
    expect(await PhoneLocation.find(), missing(LocationIssue.denied));
    phone.answer = LocationPermission.deniedForever;
    expect(await PhoneLocation.find(), missing(LocationIssue.deniedForever));
    expect(phone.positions, 0);
  });

  test('switched off: Android offers to turn it on, an iPhone needs its settings', () async {
    phone.serviceOn = false;
    phone.position = () async {
      phone.serviceOn = true; // The user agreed to Android's dialog.
      return _at(24.7, 46.6);
    };
    expect(await PhoneLocation.find(), isA<LocationFound>());
    expect(phone.limit, PhoneLocation.timeoutWithDialog);

    phone.serviceOn = false;
    phone.position = () => throw const LocationServiceDisabledException();
    expect(await PhoneLocation.find(), missing(LocationIssue.serviceOff));

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    phone.positions = 0;
    expect(await PhoneLocation.find(), missing(LocationIssue.serviceOff));
    expect(phone.positions, 0);
  });

  test('no signal: the last position if it is fresh, else the reason', () async {
    phone.position = () => throw TimeoutException('no fix');
    expect(await PhoneLocation.find(), missing(LocationIssue.noFix));
    phone.last = _at(24.8, 46.7, DateTime.now().subtract(const Duration(hours: 3)));
    expect(await PhoneLocation.find(), missing(LocationIssue.noFix));
    phone.last = _at(24.8, 46.7);
    expect((await PhoneLocation.find() as LocationFound).latitude, 24.8);
  });

  test('asked twice at once: one request, and both are answered', () async {
    final both = await Future.wait([PhoneLocation.find(), PhoneLocation.find()]);
    expect(both, everyElement(isA<LocationFound>()));
    expect(phone.positions, 1);
  });

  test('waits for another permission\'s dialog to close', () async {
    phone
      ..permission = LocationPermission.denied
      ..answer = LocationPermission.whileInUse;
    final notifications = Completer<void>();
    final other = PermissionQueue.run(() => notifications.future);
    final finding = PhoneLocation.find();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(phone.asked, 0, reason: 'Android would drop it, and never answer');
    notifications.complete();
    await other;
    expect(await finding, isA<LocationFound>());
    expect(phone.asked, 1);
  });

  test('a dialog that fails does not hold up the next', () async {
    await expectLater(PermissionQueue.run<void>(() => throw StateError('x')), throwsStateError);
    expect(await PermissionQueue.run(() async => 1), 1);
  });
}

Position _at(double lat, double lng, [DateTime? when]) => Position(
  latitude: lat,
  longitude: lng,
  timestamp: when ?? DateTime.now(),
  accuracy: 5,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

class _Phone extends GeolocatorPlatform with MockPlatformInterfaceMixin {
  bool serviceOn = true;
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission answer = LocationPermission.whileInUse;
  Future<Position> Function() position = () async => _at(24.7, 46.6);
  Position? last;
  int asked = 0;
  int positions = 0;
  Duration? limit;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceOn;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<LocationPermission> requestPermission() async {
    asked++;
    return answer;
  }

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) {
    positions++;
    limit = locationSettings?.timeLimit;
    return position();
  }

  @override
  Future<Position?> getLastKnownPosition({bool forceLocationManager = false}) async => last;
}
