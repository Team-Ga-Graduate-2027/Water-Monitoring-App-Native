import 'package:flutter/foundation.dart';

abstract final class DeviceConnection {
  static final connected = ValueNotifier(true);
  static const deviceId = 'ESP-1234-6789';
  static const lastUpdated = 'October 31, 2026, 10:38 am';
}
