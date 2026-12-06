import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/network/dio_client.dart';
import '../../data/models/captain_user_model.dart';
import '../../data/models/custody_summary_model.dart';

abstract class CaptainDutyEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class InitDutyAndCustodyEvent extends CaptainDutyEvent {
  final CaptainProfileModel profile;
  InitDutyAndCustodyEvent(this.profile);
}

class ToggleOnlineDutyEvent extends CaptainDutyEvent {
  final bool isOnline;
  ToggleOnlineDutyEvent(this.isOnline);
}

class SendGpsLocationEvent extends CaptainDutyEvent {
  final double latitude;
  final double longitude;
  final double speed;
  final double heading;
  SendGpsLocationEvent({
    required this.latitude,
    required this.longitude,
    this.speed = 25.0,
    this.heading = 0.0,
  });
}

class FetchCustodySummaryEvent extends CaptainDutyEvent {}

class CaptainDutyState extends Equatable {
  final bool isOnline;
  final String status;
  final double latitude;
  final double longitude;
  final bool isToggling;
  final bool isLoadingCustody;
  final CustodySummaryModel? custodySummary;
  final String? feedback;
  final String? error;

  const CaptainDutyState({
    this.isOnline = false,
    this.status = 'IDLE',
    this.latitude = 33.5125,
    this.longitude = 36.2780,
    this.isToggling = false,
    this.isLoadingCustody = false,
    this.custodySummary,
    this.feedback,
    this.error,
  });

  CaptainDutyState copyWith({
    bool? isOnline,
    String? status,
    double? latitude,
    double? longitude,
    bool? isToggling,
    bool? isLoadingCustody,
    CustodySummaryModel? custodySummary,
    String? feedback,
    bool clearFeedback = false,
    String? error,
  }) {
    return CaptainDutyState(
      isOnline: isOnline ?? this.isOnline,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isToggling: isToggling ?? this.isToggling,
      isLoadingCustody: isLoadingCustody ?? this.isLoadingCustody,
      custodySummary: custodySummary ?? this.custodySummary,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
      error: error,
    );
  }

  @override
  List<Object?> get props => [
        isOnline,
        status,
        latitude,
        longitude,
        isToggling,
        isLoadingCustody,
        custodySummary,
        feedback,
        error,
      ];
}

class CaptainDutyBloc extends Bloc<CaptainDutyEvent, CaptainDutyState> {
  final DioClient client;
  StreamSubscription<Position>? _gpsSubscription;

  CaptainDutyBloc(this.client) : super(const CaptainDutyState()) {
    on<InitDutyAndCustodyEvent>(_onInit);
    on<ToggleOnlineDutyEvent>(_onToggleDuty);
    on<SendGpsLocationEvent>(_onSendLocation);
    on<FetchCustodySummaryEvent>(_onFetchCustody);
  }

  Future<void> _onInit(InitDutyAndCustodyEvent event, Emitter<CaptainDutyState> emit) async {
    emit(state.copyWith(
      isOnline: event.profile.isOnline,
      status: event.profile.status,
      latitude: event.profile.currentLat,
      longitude: event.profile.currentLng,
    ));
    add(FetchCustodySummaryEvent());
    _startDeviceGpsIfPermitted();
  }

  Future<void> _startDeviceGpsIfPermitted() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        return;
      }

      _gpsSubscription?.cancel();
      _gpsSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 15,
        ),
      ).listen((pos) {
        if (state.isOnline) {
          add(SendGpsLocationEvent(
            latitude: pos.latitude,
            longitude: pos.longitude,
            speed: pos.speed,
            heading: pos.heading,
          ));
        }
      });
    } catch (_) {}
  }

  Future<void> _onToggleDuty(ToggleOnlineDutyEvent event, Emitter<CaptainDutyState> emit) async {
    emit(state.copyWith(isToggling: true, clearFeedback: true, error: null));
    try {
      final res = await client.dio.post('/captain/duty/toggle', data: {'is_online': event.isOnline});
      final capJson = res.data['captain'] as Map<String, dynamic>;
      emit(state.copyWith(
        isToggling: false,
        isOnline: capJson['is_online'] == true || capJson['is_online'] == 1,
        status: capJson['status']?.toString() ?? state.status,
        feedback: res.data['message']?.toString(),
      ));
    } catch (e) {
      emit(state.copyWith(
        isToggling: false,
        error: DioClient.extractErrorMessage(e),
      ));
    }
  }

  Future<void> _onSendLocation(SendGpsLocationEvent event, Emitter<CaptainDutyState> emit) async {
    emit(state.copyWith(latitude: event.latitude, longitude: event.longitude));
    try {
      await client.dio.post('/captain/location', data: {
        'latitude': event.latitude,
        'longitude': event.longitude,
        'speed': event.speed,
        'heading': event.heading,
      });
    } catch (_) {}
  }

  Future<void> _onFetchCustody(FetchCustodySummaryEvent event, Emitter<CaptainDutyState> emit) async {
    emit(state.copyWith(isLoadingCustody: true, error: null));
    try {
      final res = await client.dio.get('/captain/custody/summary');
      final summary = CustodySummaryModel.fromJson(res.data as Map<String, dynamic>);
      emit(state.copyWith(isLoadingCustody: false, custodySummary: summary));
    } catch (e) {
      emit(state.copyWith(isLoadingCustody: false, error: DioClient.extractErrorMessage(e)));
    }
  }

  @override
  Future<void> close() {
    _gpsSubscription?.cancel();
    return super.close();
  }
}