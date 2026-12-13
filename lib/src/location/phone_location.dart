import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:swi_core/src/location/permission_queue.dart';
import 'package:swi_core/src/logging/app_log.dart';

/// Why the phone's position is not known, so the screen can say what to do
/// about it.
enum LocationIssue {
  /// The phone's location switch is off.
  serviceOff,

  /// Refused this time; it can be asked for again.
  denied,

  /// Refused for good: only the app's settings can undo it.
  deniedForever,

  /// Allowed, and no position came.
  noFix;

  /// Only the phone's settings can undo it.
  bool get needsSettings => this == deniedForever || this == serviceOff;
}

/// Where the phone is, or why that is not known.
sealed class PhoneLocation {
  const PhoneLocation();

  /// How long to wait for a position; indoors one may never come.
  static const timeout = Duration(seconds: 12);

  /// The same with the location switch off: Android offers to turn it on
  /// first, and the user has to read that.
  static const timeoutWithDialog = Duration(seconds: 40);

  /// How old a position may be to stand in for one that did not come.
  static const _recent = Duration(minutes: 5);

  static Future<PhoneLocation>? _finding;

  /// Asks for the permission if need be, then finds the position. Never
  /// throws. Asked again while looking, it gives the same answer to both:
  /// the platform keeps one request, and forgot the first.
  static Future<PhoneLocation> find() => _finding ??= _find().whenComplete(() => _finding = null);

  static Future<PhoneLocation> _find() async {
    try {
      final serviceOn = await Geolocator.isLocationServiceEnabled();
      // Android shows its own dialog to turn it on, as the position is asked
      // for below. Elsewhere only the settings can.
      if (!serviceOn && (kIsWeb || defaultTargetPlatform != TargetPlatform.android)) {
        return const LocationMissing(LocationIssue.serviceOff);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await PermissionQueue.run(Geolocator.requestPermission);
      }
      if (permission == LocationPermission.denied) return const LocationMissing(LocationIssue.denied);
      if (permission == LocationPermission.deniedForever) return const LocationMissing(LocationIssue.deniedForever);

      return await _position(serviceOn ? timeout : timeoutWithDialog);
    } catch (e) {
      AppLog.warn('The phone location could not be read', error: e);
      return const LocationMissing(LocationIssue.noFix);
    }
  }

  static Future<PhoneLocation> _position(Duration limit) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: LocationAccuracy.high, timeLimit: limit),
      );
      return LocationFound(position.latitude, position.longitude);
    } catch (e) {
      AppLog.warn('No position', error: e);
      if (!await Geolocator.isLocationServiceEnabled()) return const LocationMissing(LocationIssue.serviceOff);
      final last = await _lastKnown();
      return last ?? const LocationMissing(LocationIssue.noFix);
    }
  }

  static Future<LocationFound?> _lastKnown() async {
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null || DateTime.now().difference(last.timestamp) > _recent) return null;
      return LocationFound(last.latitude, last.longitude);
    } catch (_) {
      // The web has none.
      return null;
    }
  }

  /// Opens the phone's settings where [issue] is undone: the location switch,
  /// or the app's permissions.
  static Future<void> openSettings(LocationIssue issue) async {
    try {
      await (issue == LocationIssue.serviceOff ? Geolocator.openLocationSettings() : Geolocator.openAppSettings());
    } catch (e) {
      AppLog.warn('The settings could not be opened', error: e);
    }
  }
}

final class LocationFound extends PhoneLocation {
  const LocationFound(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

final class LocationMissing extends PhoneLocation {
  const LocationMissing(this.issue);

  final LocationIssue issue;
}
