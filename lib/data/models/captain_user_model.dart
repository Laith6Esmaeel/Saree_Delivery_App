import 'package:equatable/equatable.dart';

class CaptainProfileModel extends Equatable {
  final int id;
  final String vehiclePlate;
  final String vehicleModel;
  final bool isOnline;
  final String status; // IDLE | BUSY | SUSPENDED
  final double currentCashCustody;
  final double maxCashLimit;
  final double currentLat;
  final double currentLng;

  const CaptainProfileModel({
    required this.id,
    required this.vehiclePlate,
    required this.vehicleModel,
    required this.isOnline,
    required this.status,
    required this.currentCashCustody,
    required this.maxCashLimit,
    required this.currentLat,
    required this.currentLng,
  });

  double get custodyUsagePercent {
    if (maxCashLimit <= 0) return 100.0;
    return (currentCashCustody / maxCashLimit) * 100.0;
  }

  CaptainProfileModel copyWith({
    bool? isOnline,
    String? status,
    double? currentCashCustody,
    double? maxCashLimit,
    double? currentLat,
    double? currentLng,
  }) {
    return CaptainProfileModel(
      id: id,
      vehiclePlate: vehiclePlate,
      vehicleModel: vehicleModel,
      isOnline: isOnline ?? this.isOnline,
      status: status ?? this.status,
      currentCashCustody: currentCashCustody ?? this.currentCashCustody,
      maxCashLimit: maxCashLimit ?? this.maxCashLimit,
      currentLat: currentLat ?? this.currentLat,
      currentLng: currentLng ?? this.currentLng,
    );
  }

  factory CaptainProfileModel.fromJson(Map<String, dynamic> json) {
    return CaptainProfileModel(
      id: (json['id'] as num).toInt(),
      vehiclePlate: json['vehicle_plate']?.toString() ?? '',
      vehicleModel: json['vehicle_model']?.toString() ?? '',
      isOnline: json['is_online'] == true || json['is_online'] == 1,
      status: json['status']?.toString() ?? 'IDLE',
      currentCashCustody: double.tryParse(json['current_cash_custody'].toString()) ?? 0.0,
      maxCashLimit: double.tryParse(json['max_cash_limit'].toString()) ?? 500000.0,
      currentLat: double.tryParse(json['current_lat'].toString()) ?? 33.5125,
      currentLng: double.tryParse(json['current_lng'].toString()) ?? 36.2780,
    );
  }

  @override
  List<Object?> get props => [
        id,
        vehiclePlate,
        vehicleModel,
        isOnline,
        status,
        currentCashCustody,
        maxCashLimit,
        currentLat,
        currentLng,
      ];
}

class CaptainUserModel extends Equatable {
  final int id;
  final String name;
  final String phone;
  final String role;
  final CaptainProfileModel? captainProfile;

  const CaptainUserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.captainProfile,
  });

  CaptainUserModel copyWith({
    String? name,
    String? phone,
    CaptainProfileModel? captainProfile,
  }) {
    return CaptainUserModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role,
      captainProfile: captainProfile ?? this.captainProfile,
    );
  }

  factory CaptainUserModel.fromJson(Map<String, dynamic> json) {
    final profileJson = json['captain_profile'] as Map<String, dynamic>?;
    return CaptainUserModel(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? 'كابتن سريع',
      phone: json['phone']?.toString() ?? '',
      role: json['role']?.toString() ?? 'CAPTAIN',
      captainProfile: profileJson != null ? CaptainProfileModel.fromJson(profileJson) : null,
    );
  }

  @override
  List<Object?> get props => [id, name, phone, role, captainProfile];
}