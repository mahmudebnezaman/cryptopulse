import 'dart:async';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../utils/logger.dart';
import 'connection_status.dart';

/// Manages a single WebSocket connection with automatic reconnection.
///
/// Design decisions:
/// - Uses [StreamController.broadcast] so both the data source (messages)
///   and the BLoC (connection status) can listen independently.
/// - Reconnection uses exponential backoff (1 s → 2 s → … → 30 s cap)
///   to avoid flooding the server on persistent failures.
/// - A [_shouldReconnect] flag distinguishes a dropped connection (reconnect)
///   from an intentional [disconnect] call (don't reconnect).
/// - Reconnect scheduling uses [Timer] instead of [Future.delayed] so it
///   can be cancelled synchronously in [disconnect] / [dispose].
class WebSocketService {
  WebSocketChannel? _channel;
  StreamSubscription? _channelSubscription;
  Timer? _reconnectTimer;

  /// URL currently connected (or last attempted). Stored so reconnect
  /// can re-use it without the caller passing it again.
  String? _url;

  bool _shouldReconnect = false;
  int _reconnectAttempts = 0;

  static const int _maxBackoffSeconds = 30;

  final _messageController = StreamController<dynamic>.broadcast();
  final _statusController = StreamController<ConnectionStatus>.broadcast();

  /// Stream of raw messages from the WebSocket (typically JSON strings).
  Stream<dynamic> get messages => _messageController.stream;

  /// Stream of connection status changes.
  Stream<ConnectionStatus> get statusStream => _statusController.stream;

  /// Opens a WebSocket connection to [url].
  ///
  /// If a connection already exists it is torn down first, ensuring
  /// idempotent calls from the BLoC's ConnectToMarket handler.
  void connect(String url) {
    _url = url;
    _shouldReconnect = true;
    _tearDownChannel();
    _cancelReconnectTimer();
    _doConnect(url);
  }

  /// Intentionally closes the connection. No automatic reconnect will occur.
  void disconnect() {
    _shouldReconnect = false;
    _cancelReconnectTimer();
    _tearDownChannel();
    _statusController.add(ConnectionStatus.disconnected);
  }

  /// Releases all resources. Call once when the service is no longer needed.
  void dispose() {
    disconnect();
    _messageController.close();
    _statusController.close();
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  void _doConnect(String url) {
    _statusController.add(ConnectionStatus.connecting);
    appLogger.i('WebSocket connecting to $url');

    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
    } catch (e) {
      // Immediate failure (e.g. invalid URI). Surface as error + reconnect.
      appLogger.e('WebSocket connect threw: $e');
      _onConnectionFailure();
      return;
    }

    _channelSubscription = _channel!.stream.listen(
      _onMessage,
      onError: _onStreamError,
      onDone: _onStreamDone,
    );
  }

  void _onMessage(dynamic message) {
    // First message confirms the connection is live.
    if (_reconnectAttempts > 0) {
      _reconnectAttempts = 0; // reset backoff on success
    }
    _statusController.add(ConnectionStatus.connected);
    _messageController.add(message);
  }

  void _onStreamError(Object error) {
    appLogger.e('WebSocket stream error: $error');
    _onConnectionFailure();
  }

  void _onStreamDone() {
    appLogger.w('WebSocket stream closed');
    if (_shouldReconnect) {
      _statusController.add(ConnectionStatus.disconnected);
      _scheduleReconnect();
    }
  }

  void _onConnectionFailure() {
    _statusController.add(ConnectionStatus.error);
    if (_shouldReconnect) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    _cancelReconnectTimer();
    final delay = _calculateBackoff();
    appLogger.i('Scheduling reconnect in ${delay.inSeconds}s '
        '(attempt ${_reconnectAttempts + 1})');

    _reconnectTimer = Timer(delay, () {
      _reconnectAttempts++;
      if (_url != null && _shouldReconnect) {
        _doConnect(_url!);
      }
    });
  }

  Duration _calculateBackoff() {
    // Exponential backoff: 1, 2, 4, 8, 16, 30, 30, 30 …
    final seconds = (1 << _reconnectAttempts).clamp(1, _maxBackoffSeconds);
    return Duration(seconds: seconds);
  }

  void _tearDownChannel() {
    _channelSubscription?.cancel();
    _channelSubscription = null;
    _channel?.sink.close();
    _channel = null;
  }

  void _cancelReconnectTimer() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }
}
