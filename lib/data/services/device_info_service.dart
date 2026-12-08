import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

import '../models/device_snapshot.dart';

/// Captures the device context that is appended to every report.
class DeviceInfoService {
  DeviceInfoService({DeviceInfoPlugin? plugin})
    : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;

  Future<DeviceSnapshot> snapshot() async {
    try {
      if (Platform.isAndroid) {
        final AndroidDeviceInfo info = await _plugin.androidInfo;
        final String manufacturer = info.manufacturer.trim();
        final String model = info.model.trim();
        final String displayModel =
            manufacturer.isEmpty ||
                model.toLowerCase().startsWith(manufacturer.toLowerCase())
            ? model
            : '$manufacturer $model';
        return DeviceSnapshot(
          model: displayModel.isEmpty ? 'Android device' : displayModel,
          os: 'Android ${info.version.release} (API ${info.version.sdkInt})',
        );
      }

      if (Platform.isIOS) {
        final IosDeviceInfo info = await _plugin.iosInfo;
        return DeviceSnapshot(
          model: info.model.isEmpty ? info.utsname.machine : info.model,
          os: 'iOS ${info.systemVersion}',
        );
      }

      if (Platform.isMacOS) {
        final MacOsDeviceInfo info = await _plugin.macOsInfo;
        return DeviceSnapshot(model: info.model, os: 'macOS ${info.osRelease}');
      }

      if (Platform.isWindows) {
        final WindowsDeviceInfo info = await _plugin.windowsInfo;
        return DeviceSnapshot(
          model: info.productName,
          os: 'Windows ${info.majorVersion}.${info.minorVersion}.${info.buildNumber}',
        );
      }

      if (Platform.isLinux) {
        final LinuxDeviceInfo info = await _plugin.linuxInfo;
        return DeviceSnapshot(
          model: info.prettyName,
          os: 'Linux ${info.versionId ?? ''}'.trim(),
        );
      }
    } catch (_) {
      // Fall back to a generic snapshot below.
    }

    return DeviceSnapshot(
      model: 'Unknown device',
      os: Platform.operatingSystem,
    );
  }
}
