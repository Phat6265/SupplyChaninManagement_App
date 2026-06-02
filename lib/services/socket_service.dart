import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../config/api_config.dart';
import '../models/notification_model.dart';

/// Socket.IO service — connects to notification-service for realtime updates
/// Events listened:
///   - `notification:user` — targeted notification for this user
///   - `notification:broadcast` — broadcast notification to all users
class SocketService {
  IO.Socket? _socket;
  bool _isConnected = false;

  /// Callbacks
  void Function(AppNotification notification)? onNotification;
  void Function(bool connected)? onConnectionChange;

  /// Whether the socket is currently connected
  bool get isConnected => _isConnected;

  /// Connect to the notification service Socket.IO server
  /// [userId] — current user's ID (to join their room)
  /// [role] — current user's role (to join role-based room)
  void connect({required String userId, required String role}) {
    if (_socket != null) {
      disconnect();
    }

    _socket = IO.io(
      ApiConfig.socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionDelay(2000)
          .setReconnectionAttempts(10)
          .build(),
    );

    _socket!.onConnect((_) {
      _isConnected = true;
      onConnectionChange?.call(true);

      // Join user-specific room
      _socket!.emit('join:user', userId);
      // Join role-based room
      _socket!.emit('join:role', role);

      print('[SocketService] Connected — joined user:$userId, role:$role');
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      onConnectionChange?.call(false);
      print('[SocketService] Disconnected');
    });

    _socket!.onConnectError((err) {
      _isConnected = false;
      onConnectionChange?.call(false);
      print('[SocketService] Connection error: $err');
    });

    _socket!.onReconnect((_) {
      _isConnected = true;
      onConnectionChange?.call(true);
      // Rejoin rooms on reconnect
      _socket!.emit('join:user', userId);
      _socket!.emit('join:role', role);
      print('[SocketService] Reconnected');
    });

    // ── Listen for notifications ──
    _socket!.on('notification:user', (data) {
      _handleNotification(data);
    });

    _socket!.on('notification:broadcast', (data) {
      _handleNotification(data);
    });

    _socket!.connect();
  }

  void _handleNotification(dynamic data) {
    try {
      if (data is Map<String, dynamic>) {
        final notification = AppNotification.fromJson(data);
        onNotification?.call(notification);
      }
    } catch (e) {
      print('[SocketService] Failed to parse notification: $e');
    }
  }

  /// Disconnect from Socket.IO
  void disconnect() {
    _socket?.dispose();
    _socket = null;
    _isConnected = false;
    onConnectionChange?.call(false);
    print('[SocketService] Disconnected and disposed');
  }
}
