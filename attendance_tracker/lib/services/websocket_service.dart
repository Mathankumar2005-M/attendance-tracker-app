import 'package:web_socket_channel/web_socket_channel.dart';
import '../constants/app_constants.dart';

class WebSocketService {
  WebSocketChannel? _channel;

  void connect(int subjectId, Function(dynamic) onMessage) {
    _channel = WebSocketChannel.connect(
      Uri.parse('${AppConstants.wsUrl}/ws/$subjectId'),
    );

    _channel!.stream.listen(
      (message) => onMessage(message),
      onError: (error) => print('WebSocket error: $error'),
      onDone: () => print('WebSocket closed'),
    );
  }

  void sendMessage(String message) {
    _channel?.sink.add(message);
  }

  void disconnect() {
    _channel?.sink.close();
  }
}