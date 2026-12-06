import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/network/dio_client.dart';
import '../../data/models/captain_user_model.dart';

abstract class CaptainAuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class CheckCaptainSessionEvent extends CaptainAuthEvent {}

class CaptainPhoneLoginEvent extends CaptainAuthEvent {
  final String phone;
  CaptainPhoneLoginEvent(this.phone);
  @override
  List<Object?> get props => [phone];
}

class UpdateCaptainProfileEvent extends CaptainAuthEvent {
  final String name;
  final String phone;
  UpdateCaptainProfileEvent({required this.name, required this.phone});
}

class SyncCaptainProfileDataEvent extends CaptainAuthEvent {
  final CaptainProfileModel updatedProfile;
  SyncCaptainProfileDataEvent(this.updatedProfile);
}

class CaptainLogoutEvent extends CaptainAuthEvent {}

abstract class CaptainAuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CaptainAuthInitial extends CaptainAuthState {}

class CaptainAuthLoading extends CaptainAuthState {}

class CaptainUnauthenticated extends CaptainAuthState {}

class CaptainAuthenticated extends CaptainAuthState {
  final CaptainUserModel user;
  final bool isUpdating;
  final String? feedbackMessage;
  final String? errorMessage;

  CaptainAuthenticated(
    this.user, {
    this.isUpdating = false,
    this.feedbackMessage,
    this.errorMessage,
  });

  CaptainAuthenticated copyWith({
    CaptainUserModel? user,
    bool? isUpdating,
    String? feedbackMessage,
    String? errorMessage,
  }) {
    return CaptainAuthenticated(
      user ?? this.user,
      isUpdating: isUpdating ?? this.isUpdating,
      feedbackMessage: feedbackMessage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [user, isUpdating, feedbackMessage, errorMessage];
}

class CaptainAuthError extends CaptainAuthState {
  final String message;
  CaptainAuthError(this.message);
  @override
  List<Object?> get props => [message];
}

class CaptainAuthBloc extends Bloc<CaptainAuthEvent, CaptainAuthState> {
  final DioClient client;
  final SharedPreferences prefs;

  CaptainAuthBloc({required this.client, required this.prefs}) : super(CaptainAuthInitial()) {
    on<CheckCaptainSessionEvent>(_onCheckSession);
    on<CaptainPhoneLoginEvent>(_onLogin);
    on<UpdateCaptainProfileEvent>(_onUpdateProfile);
    on<SyncCaptainProfileDataEvent>(_onSyncProfile);
    on<CaptainLogoutEvent>(_onLogout);
  }

  Future<void> _onCheckSession(CheckCaptainSessionEvent event, Emitter<CaptainAuthState> emit) async {
    final token = prefs.getString('captain_auth_token');
    if (token == null || token.isEmpty) {
      emit(CaptainUnauthenticated());
      return;
    }

    try {
      final res = await client.dio.get('/auth/me');
      final user = CaptainUserModel.fromJson(res.data['user'] as Map<String, dynamic>);
      if (user.role != 'CAPTAIN' || user.captainProfile == null) {
        await prefs.remove('captain_auth_token');
        emit(CaptainUnauthenticated());
        return;
      }
      emit(CaptainAuthenticated(user));
    } catch (_) {
      await prefs.remove('captain_auth_token');
      emit(CaptainUnauthenticated());
    }
  }

  Future<void> _onLogin(CaptainPhoneLoginEvent event, Emitter<CaptainAuthState> emit) async {
    emit(CaptainAuthLoading());
    try {
      // طلب رمز التحقق وتأكيده تلقائياً في بيئة التطوير دون إزعاج الكابتن
      final otpRes = await client.dio.post('/auth/send-otp', data: {'phone': event.phone});
      final otpCode = otpRes.data['dev_otp']?.toString() ?? '1234';

      final verifyRes = await client.dio.post('/auth/verify-otp', data: {
        'phone': event.phone,
        'otp': otpCode,
      });

      final user = CaptainUserModel.fromJson(verifyRes.data['user'] as Map<String, dynamic>);
      if (user.role != 'CAPTAIN' || user.captainProfile == null) {
        emit(CaptainAuthError('هذا الرقم غير مسجل ككابتن توصيل لدى إدارة سريع.'));
        return;
      }

      final token = verifyRes.data['token']?.toString() ?? '';
      await prefs.setString('captain_auth_token', token);
      emit(CaptainAuthenticated(user));
    } catch (e) {
      emit(CaptainAuthError(DioClient.extractErrorMessage(e)));
    }
  }

  Future<void> _onUpdateProfile(UpdateCaptainProfileEvent event, Emitter<CaptainAuthState> emit) async {
    final current = state;
    if (current is! CaptainAuthenticated) return;

    emit(current.copyWith(isUpdating: true, feedbackMessage: null, errorMessage: null));
    try {
      final res = await client.dio.put('/auth/profile', data: {
        'name': event.name,
        'phone': event.phone,
      });
      final updated = CaptainUserModel.fromJson(res.data['user'] as Map<String, dynamic>);
      emit(CaptainAuthenticated(
        updated,
        isUpdating: false,
        feedbackMessage: res.data['message']?.toString() ?? 'تم تحديث بياناتك بنجاح.',
      ));
    } catch (e) {
      emit(current.copyWith(
        isUpdating: false,
        errorMessage: DioClient.extractErrorMessage(e),
      ));
    }
  }

  void _onSyncProfile(SyncCaptainProfileDataEvent event, Emitter<CaptainAuthState> emit) {
    final current = state;
    if (current is CaptainAuthenticated) {
      emit(current.copyWith(user: current.user.copyWith(captainProfile: event.updatedProfile)));
    }
  }

  Future<void> _onLogout(CaptainLogoutEvent event, Emitter<CaptainAuthState> emit) async {
    try {
      await client.dio.post('/auth/logout');
    } catch (_) {}
    await prefs.remove('captain_auth_token');
    emit(CaptainUnauthenticated());
  }
}