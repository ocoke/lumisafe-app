import 'package:cloud_firestore/cloud_firestore.dart';

class OTPData {
  late Timestamp created_at;
  late String deviceId;
  late Timestamp expired_at;
  late bool verified;
  late String? userId;

  OTPData({
    required this.userId,
    required this.expired_at,
    required this.verified,
    required this.deviceId,
    required this.created_at,
  });

  factory OTPData.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    return OTPData(
      userId: data!['userId'],
      expired_at: data['expired_at'],
      verified: data['verified'],
      deviceId: data['deviceId'],
      created_at: data['created_at'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'expired_at': expired_at,
      'verified': verified,
      'deviceId': deviceId,
      'created_at': created_at,
    };
  }
}

class PairingArguments {
  final String deviceId;
  PairingArguments(this.deviceId);
}

class SetupWifiArguments {
  final String wifiSSID;
  final String wifiPassword;
  final String wifiSecurity;
  SetupWifiArguments(this.wifiSSID, this.wifiPassword, this.wifiSecurity);
}

class DetailArguments {
  final String deviceId;
  final String deviceName;
  DetailArguments(this.deviceId, this.deviceName);
}

class DeviceSettingsArguments {
  final String deviceId;
  final String deviceName;
  final String? deviceType;
  DeviceSettingsArguments({
    required this.deviceId,
    required this.deviceName,
    this.deviceType,
  });
}
