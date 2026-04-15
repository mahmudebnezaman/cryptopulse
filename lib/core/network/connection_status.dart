/// Represents the current state of the WebSocket connection.
///
/// Used across layers to communicate connection health — from the
/// WebSocketService up through the BLoC to the UI.
enum ConnectionStatus {
  /// Attempting to establish a WebSocket connection.
  connecting,

  /// WebSocket connection is active and receiving data.
  connected,

  /// WebSocket connection has been closed (intentionally or unexpectedly).
  disconnected,

  /// An error occurred during connection or data reception.
  error,
}
