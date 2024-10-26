import 'package:cloud_firestore/cloud_firestore.dart';

class OTPData {
  late Timestamp created_at;
  late String deviceId;
  late String otp;
  late Timestamp expired_at;
  late bool verified;
  late String? userId;

}