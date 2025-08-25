import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:logger/logger.dart';
import 'app.dart';

enum SocketMessageType {
  newTask,
  notification,
  noAcceptedRide,
  locationUpdate,
  sendAcceptance,
  sendApply,
  rideStatusUpdate, // إضافة نوع جديد لحالة الرحلة
  unknown,
}

class SocketManager {
  static final SocketManager _instance = SocketManager._internal();

  factory SocketManager() => _instance;

  SocketManager._internal();

  final Logger _logger = Logger();
  WebSocketChannel? _channel;
  StreamController<dynamic>? _internalController;
  Stream<dynamic>? _internalStream;
  StreamSubscription? _subscription;

  bool _isConnected = false;
  String? _token;
  String? get token => _token;

  Stream<dynamic>? get stream => _internalStream;

  void connect(String token) {
    _token = token;
    _startConnection();
  }

  void _startConnection() {
    if (_isConnected || _token == null) {
      _logger.w('⚠️ لا يمكن الاتصال: متصل بالفعل أو التوكن غير موجود');
      return;
    }

    final cleanToken = _token!.split('#').first;
    final uri = Uri.parse('wss://ridenew-production-d802.up.railway.app/ws/?$cleanToken');
    _logger.i('🔌 محاولة الاتصال بـ WebSocket: $uri');
    try {
      _channel = WebSocketChannel.connect(uri);
      _internalController = StreamController.broadcast();
      _internalStream = _internalController!.stream;

      _subscription = _channel!.stream.listen(
        _handleMessage,
        onError: _handleError,
        onDone: _handleDone,
        cancelOnError: true,
      );

      _isConnected = true;
      _logger.i('✅ تم الاتصال بـ WebSocket بنجاح.');
    } catch (e) {
      _logger.e('❌ فشل الاتصال بـ WebSocket: $e');
      _reconnect();
    }
  }

  void disconnect() {
    try {
      if (_channel != null) {
        _channel!.sink.close();
        _channel = null;
        _logger.d('WebSocket disconnected');
      }
    } catch (e) {
      _logger.e('WebSocket disconnection error: $e');
    }
  }

  void _handleMessage(dynamic message) {
    _logger.d('📩 WebSocket message received: $message');

    try {
      final data = jsonDecode(message);
      if (data is Map<String, dynamic>) {
        final type = _getMessageType(data);
        _logger.i('🎯 Message type: $type');
        _internalController?.sink.add({'type': type, 'data': data});
      } else {
        _logger.w('⚠️ Invalid message format.');
      }
    } catch (e) {
      _logger.e('❌ Failed to parse WebSocket message: $e');
    }
  }

  void _handleError(dynamic error) {
    _logger.e('❗ WebSocket error: $error');
    _reconnect();
  }

  void _handleDone() {
    _logger.w('⚠️ WebSocket connection closed.');
    _isConnected = false;
    _reconnect();
  }

  void _reconnect() {
    _logger.i('🔁 Reconnecting in 5 seconds...');
    Future.delayed(Duration(seconds: 5), () {
      _disconnect();
      _startConnection();
    });
  }

  void _disconnect() {
    _subscription?.cancel();
    _channel?.sink.close();
    _internalController?.close();

    _channel = null;
    _subscription = null;
    _internalController = null;
    _internalStream = null;
    _isConnected = false;

    _logger.i('🔌 Disconnected cleanly.');
  }

  void dispose() => _disconnect();

  SocketMessageType _getMessageType(Map<String, dynamic> data) {
    final type = data['type'];
    switch (type) {
      case 'new_task':
        return SocketMessageType.newTask;
      case 'notification':
        return SocketMessageType.notification;
      case 'location_update':
      case 'location':
        return SocketMessageType.locationUpdate;
      case 'send_acceptance':
        return SocketMessageType.sendAcceptance;
      case 'send_apply':
        return SocketMessageType.sendApply;
      case 'ride_status_update':
        return SocketMessageType.rideStatusUpdate;
      default:
        return SocketMessageType.unknown;
    }
  }

  void sendMessage(Map<String, dynamic> message) {
    if (_channel != null) {
      final jsonString = jsonEncode(message);
      _logger.i('📤 Sending WebSocket message: $jsonString');
      _channel!.sink.add(jsonString);
    } else {
      _logger.w('⚠️ Tried to send message but socket is not connected.');
    }
  }
}