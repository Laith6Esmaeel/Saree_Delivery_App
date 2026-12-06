import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config/api_config.dart';

class CaptainReverbService {
  final Dio dio;
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  String? _socketId;

  CaptainReverbService(this.dio);

  void subscribeToCaptainChannel({
    required int captainId,
    required void Function(Map<String, dynamic> payload) onOfferReceived,
  }) {
    disconnect();

    final channelName = 'private-captain.$captainId';

    try {
      _channel = WebSocketChannel.connect(Uri.parse(ApiConfig.reverbWsUrl));
      _subscription = _channel!.stream.listen(
        (rawMessage) async {
          final decoded = jsonDecode(rawMessage.toString()) as Map<String, dynamic>;
          final event = decoded['event']?.toString() ?? '';

          if (event == 'pusher:connection_established') {
            final connData = jsonDecode(decoded['data'].toString()) as Map<String, dynamic>;
            _socketId = connData['socket_id']?.toString();
            if (_socketId != null) {
              await _authenticateAndSubscribe(_socketId!, channelName);
            }
          } else if (event == 'OrderOfferReceived') {
            final payload = _parseEventData(decoded['data']);
            onOfferReceived(payload);
          }
        },
        onError: (_) {},
      );
    } catch (_) {
      // في حال عدم تشغيل Reverb يعمل الفحص الاحتياطي التلقائي كل 6 ثوانٍ
    }
  }

  Future<void> _authenticateAndSubscribe(String socketId, String channelName) async {
    try {
      final response = await dio.post(
        ApiConfig.broadcastingAuthUrl,
        data: {
          'socket_id': socketId,
          'channel_name': channelName,
        },
      );

      final authSignature = response.data['auth']?.toString();
      if (authSignature != null && _channel != null) {
        _channel!.sink.add(
          jsonEncode({
            'event': 'pusher:subscribe',
            'data': {
              'auth': authSignature,
              'channel': channelName,
            },
          }),
        );
      }
    } catch (_) {}
  }

  Map<String, dynamic> _parseEventData(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is String && raw.isNotEmpty) {
      return jsonDecode(raw) as Map<String, dynamic>;
    }
    return {};
  }

  void disconnect() {
    _subscription?.cancel();
    _subscription = null;
    _channel?.sink.close();
    _channel = null;
    _socketId = null;
  }
}