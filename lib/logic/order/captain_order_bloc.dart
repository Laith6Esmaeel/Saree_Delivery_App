import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/network/captain_reverb_service.dart';
import '../../core/network/dio_client.dart';
import '../../data/models/captain_order_model.dart';

abstract class CaptainOrderEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class StartCaptainMissionListenerEvent extends CaptainOrderEvent {
  final int captainId;
  StartCaptainMissionListenerEvent(this.captainId);
}

class FetchActiveMissionEvent extends CaptainOrderEvent {}

class IncomingOfferEvent extends CaptainOrderEvent {
  final PendingOfferModel offer;
  IncomingOfferEvent(this.offer);
}

class CountdownTickEvent extends CaptainOrderEvent {}

class AcceptOfferEvent extends CaptainOrderEvent {
  final int assignmentId;
  AcceptOfferEvent(this.assignmentId);
}

class RejectOfferEvent extends CaptainOrderEvent {
  final int assignmentId;
  final String reason;
  RejectOfferEvent({required this.assignmentId, required this.reason});
}

class ArriveAtSubOrderEvent extends CaptainOrderEvent {
  final int subOrderId;
  ArriveAtSubOrderEvent(this.subOrderId);
}

class PickupFromSubOrderEvent extends CaptainOrderEvent {
  final int subOrderId;
  PickupFromSubOrderEvent(this.subOrderId);
}

class ArriveAtErrandEvent extends CaptainOrderEvent {
  final int orderId;
  ArriveAtErrandEvent(this.orderId);
}

class CompleteErrandPickupEvent extends CaptainOrderEvent {
  final int orderId;
  CompleteErrandPickupEvent(this.orderId);
}

class SubmitCaptainInvoiceEvent extends CaptainOrderEvent {
  final int orderId;
  final String vendorName;
  final String vendorPhone;
  final List items;
  final File? receiptImage;

  SubmitCaptainInvoiceEvent({
    required this.orderId,
    required this.vendorName,
    required this.vendorPhone,
    required this.items,
    this.receiptImage,
  });
}

class DeliverOrderAndCollectCashEvent extends CaptainOrderEvent {
  final int orderId;
  DeliverOrderAndCollectCashEvent(this.orderId);
}

class CaptainOrderState extends Equatable {
  final bool isLoading;
  final bool isActionBusy;
  final PendingOfferModel? pendingOffer;
  final int offerSecondsLeft;
  final CaptainOrderModel? activeOrder;
  final bool invoiceSubmittedSuccess;
  final bool orderDeliveredSuccess;
  final String? feedback;
  final String? error;

  const CaptainOrderState({
    this.isLoading = false,
    this.isActionBusy = false,
    this.pendingOffer,
    this.offerSecondsLeft = 0,
    this.activeOrder,
    this.invoiceSubmittedSuccess = false,
    this.orderDeliveredSuccess = false,
    this.feedback,
    this.error,
  });

  CaptainOrderState copyWith({
    bool? isLoading,
    bool? isActionBusy,
    PendingOfferModel? pendingOffer,
    bool clearOffer = false,
    int? offerSecondsLeft,
    CaptainOrderModel? activeOrder,
    bool clearActiveOrder = false,
    bool? invoiceSubmittedSuccess,
    bool? orderDeliveredSuccess,
    String? feedback,
    bool clearFeedback = false,
    String? error,
  }) {
    return CaptainOrderState(
      isLoading: isLoading ?? this.isLoading,
      isActionBusy: isActionBusy ?? this.isActionBusy,
      pendingOffer: clearOffer ? null : (pendingOffer ?? this.pendingOffer),
      offerSecondsLeft: offerSecondsLeft ?? this.offerSecondsLeft,
      activeOrder: clearActiveOrder ? null : (activeOrder ?? this.activeOrder),
      invoiceSubmittedSuccess: invoiceSubmittedSuccess ?? false,
      orderDeliveredSuccess: orderDeliveredSuccess ?? false,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
      error: error,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isActionBusy,
        pendingOffer,
        offerSecondsLeft,
        activeOrder,
        invoiceSubmittedSuccess,
        orderDeliveredSuccess,
        feedback,
        error,
      ];
}

class CaptainOrderBloc extends Bloc<CaptainOrderEvent, CaptainOrderState> {
  final DioClient client;
  final CaptainReverbService reverbService;
  Timer? _pollingTimer;
  Timer? _countdownTimer;

  CaptainOrderBloc({required this.client, required this.reverbService})
      : super(const CaptainOrderState()) {
    on<StartCaptainMissionListenerEvent>(_onStartListening);
    on<FetchActiveMissionEvent>(_onFetchActive);
    on<IncomingOfferEvent>(_onIncomingOffer);
    on<CountdownTickEvent>(_onTick);
    on<AcceptOfferEvent>(_onAcceptOffer);
    on<RejectOfferEvent>(_onRejectOffer);
    on<ArriveAtSubOrderEvent>(_onArriveSubOrder);
    on<PickupFromSubOrderEvent>(_onPickupSubOrder);
    on<ArriveAtErrandEvent>(_onArriveErrand);
    on<CompleteErrandPickupEvent>(_onCompleteErrand);
    on<SubmitCaptainInvoiceEvent>(_onSubmitInvoice);
    on<DeliverOrderAndCollectCashEvent>(_onDeliverOrder);
  }

  Future<void> _onStartListening(
    StartCaptainMissionListenerEvent event,
    Emitter<CaptainOrderState> emit,
  ) async {
    add(FetchActiveMissionEvent());

    reverbService.subscribeToCaptainChannel(
      captainId: event.captainId,
      onOfferReceived: (payload) {
        final offer = PendingOfferModel.fromJson(payload);
        add(IncomingOfferEvent(offer));
      },
    );

    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      add(FetchActiveMissionEvent());
    });
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(CountdownTickEvent());
    });
  }

  void _onIncomingOffer(IncomingOfferEvent event, Emitter<CaptainOrderState> emit) {
    final secs = event.offer.remainingSeconds;
    if (secs <= 0) return;
    emit(state.copyWith(pendingOffer: event.offer, offerSecondsLeft: secs, error: null));
    _startCountdown();
  }

  void _onTick(CountdownTickEvent event, Emitter<CaptainOrderState> emit) {
    final offer = state.pendingOffer;
    if (offer == null) {
      _countdownTimer?.cancel();
      return;
    }

    final left = offer.remainingSeconds;
    if (left <= 0) {
      _countdownTimer?.cancel();
      emit(state.copyWith(clearOffer: true, offerSecondsLeft: 0));
      add(FetchActiveMissionEvent());
    } else {
      emit(state.copyWith(offerSecondsLeft: left));
    }
  }

  Future<void> _onFetchActive(FetchActiveMissionEvent event, Emitter<CaptainOrderState> emit) async {
    try {
      final res = await client.dio.get('/captain/orders/active');
      final offerJson = res.data['pending_offer'] as Map<String, dynamic>?;
      final activeJson = res.data['active_order'] as Map<String, dynamic>?;

      PendingOfferModel? offer;
      int secsLeft = 0;
      if (offerJson != null) {
        offer = PendingOfferModel.fromJson(offerJson);
        secsLeft = offer.remainingSeconds;
        if (secsLeft > 0) {
          _startCountdown();
        } else {
          offer = null;
        }
      }

      emit(state.copyWith(
        isLoading: false,
        pendingOffer: offer,
        clearOffer: offer == null,
        offerSecondsLeft: secsLeft,
        activeOrder: activeJson != null ? CaptainOrderModel.fromJson(activeJson) : null,
        clearActiveOrder: activeJson == null,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: DioClient.extractErrorMessage(e)));
    }
  }

  Future<void> _onAcceptOffer(AcceptOfferEvent event, Emitter<CaptainOrderState> emit) async {
    emit(state.copyWith(isActionBusy: true, error: null, clearFeedback: true));
    try {
      final res = await client.dio.post('/captain/assignments/${event.assignmentId}/accept');
      _countdownTimer?.cancel();
      final order = CaptainOrderModel.fromJson(res.data['order'] as Map<String, dynamic>);
      emit(state.copyWith(
        isActionBusy: false,
        clearOffer: true,
        offerSecondsLeft: 0,
        activeOrder: order,
        feedback: res.data['message']?.toString(),
      ));
    } catch (e) {
      emit(state.copyWith(
        isActionBusy: false,
        clearOffer: true,
        error: DioClient.extractErrorMessage(e),
      ));
    }
  }

  Future<void> _onRejectOffer(RejectOfferEvent event, Emitter<CaptainOrderState> emit) async {
    emit(state.copyWith(isActionBusy: true, error: null, clearFeedback: true));
    try {
      final res = await client.dio.post(
        '/captain/assignments/${event.assignmentId}/reject',
        data: {'reason': event.reason},
      );
      _countdownTimer?.cancel();
      emit(state.copyWith(
        isActionBusy: false,
        clearOffer: true,
        offerSecondsLeft: 0,
        feedback: res.data['message']?.toString(),
      ));
    } catch (e) {
      emit(state.copyWith(isActionBusy: false, error: DioClient.extractErrorMessage(e)));
    }
  }

  Future<void> _onArriveSubOrder(ArriveAtSubOrderEvent event, Emitter<CaptainOrderState> emit) async {
    emit(state.copyWith(isActionBusy: true, error: null, clearFeedback: true));
    try {
      final res = await client.dio.post('/captain/sub-orders/${event.subOrderId}/arrived');
      final order = CaptainOrderModel.fromJson(res.data['order'] as Map<String, dynamic>);
      emit(state.copyWith(
        isActionBusy: false,
        activeOrder: order,
        feedback: res.data['message']?.toString(),
      ));
    } catch (e) {
      emit(state.copyWith(isActionBusy: false, error: DioClient.extractErrorMessage(e)));
    }
  }

  Future<void> _onPickupSubOrder(PickupFromSubOrderEvent event, Emitter<CaptainOrderState> emit) async {
    emit(state.copyWith(isActionBusy: true, error: null, clearFeedback: true));
    try {
      final res = await client.dio.post('/captain/sub-orders/${event.subOrderId}/picked-up');
      final order = CaptainOrderModel.fromJson(res.data['order'] as Map<String, dynamic>);
      emit(state.copyWith(
        isActionBusy: false,
        activeOrder: order,
        feedback: res.data['message']?.toString(),
      ));
    } catch (e) {
      emit(state.copyWith(isActionBusy: false, error: DioClient.extractErrorMessage(e)));
    }
  }

  Future<void> _onArriveErrand(ArriveAtErrandEvent event, Emitter<CaptainOrderState> emit) async {
    emit(state.copyWith(isActionBusy: true, error: null, clearFeedback: true));
    try {
      final res = await client.dio.post('/captain/orders/${event.orderId}/errand-arrived');
      final order = CaptainOrderModel.fromJson(res.data['order'] as Map<String, dynamic>);
      emit(state.copyWith(
        isActionBusy: false,
        activeOrder: order,
        feedback: res.data['message']?.toString(),
      ));
    } catch (e) {
      emit(state.copyWith(isActionBusy: false, error: DioClient.extractErrorMessage(e)));
    }
  }

  Future<void> _onCompleteErrand(CompleteErrandPickupEvent event, Emitter<CaptainOrderState> emit) async {
    emit(state.copyWith(isActionBusy: true, error: null, clearFeedback: true));
    try {
      final res = await client.dio.post('/captain/orders/${event.orderId}/errand-picked-up');
      final order = CaptainOrderModel.fromJson(res.data['order'] as Map<String, dynamic>);
      emit(state.copyWith(
        isActionBusy: false,
        activeOrder: order,
        feedback: res.data['message']?.toString(),
      ));
    } catch (e) {
      emit(state.copyWith(isActionBusy: false, error: DioClient.extractErrorMessage(e)));
    }
  }

  Future<void> _onSubmitInvoice(SubmitCaptainInvoiceEvent event, Emitter<CaptainOrderState> emit) async {
    emit(state.copyWith(isActionBusy: true, error: null, clearFeedback: true));
    try {
      final formMap = <String, dynamic>{
        'vendor_name': event.vendorName,
        'vendor_phone': event.vendorPhone,
      };

      for (int i = 0; i < event.items.length; i++) {
        formMap['items[$i][item_name]'] = event.items[i]['item_name'];
        formMap['items[$i][quantity]'] = event.items[i]['quantity'];
        formMap['items[$i][price]'] = event.items[i]['price'];
      }

      if (event.receiptImage != null) {
        formMap['receipt_image'] = await MultipartFile.fromFile(
          event.receiptImage!.path,
          filename: event.receiptImage!.path.split('/').last,
        );
      }

      final res = await client.dio.post(
        '/captain/orders/${event.orderId}/invoices',
        data: FormData.fromMap(formMap),
      );

      final updatedOrder = CaptainOrderModel.fromJson(res.data['order'] as Map<String, dynamic>);
      emit(state.copyWith(
        isActionBusy: false,
        activeOrder: updatedOrder,
        invoiceSubmittedSuccess: true,
        feedback: res.data['message']?.toString(),
      ));
    } catch (e) {
      emit(state.copyWith(isActionBusy: false, error: DioClient.extractErrorMessage(e)));
    }
  }

  Future<void> _onDeliverOrder(DeliverOrderAndCollectCashEvent event, Emitter<CaptainOrderState> emit) async {
    emit(state.copyWith(isActionBusy: true, error: null, clearFeedback: true));
    try {
      final res = await client.dio.post('/captain/orders/${event.orderId}/deliver');
      emit(state.copyWith(
        isActionBusy: false,
        clearActiveOrder: true,
        orderDeliveredSuccess: true,
        feedback: res.data['message']?.toString(),
      ));
    } catch (e) {
      emit(state.copyWith(isActionBusy: false, error: DioClient.extractErrorMessage(e)));
    }
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    _countdownTimer?.cancel();
    reverbService.disconnect();
    return super.close();
  }
}