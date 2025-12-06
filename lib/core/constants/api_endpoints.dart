class ApiEndpoints {
  /// CHANGE THIS to your PC IP + FastAPI port.
  static const String serverIP = '10.94.30.58';
  static const String serverPort = '2004';

  static String get baseUrl {
    // Android physical device OR emulator -> use host IP directly
    return 'http://$serverIP:$serverPort';
  }

  // Endpoints
  static const String predict = '/predict';
  static const String chatHistory = '/chat/history';
  static const String expertTicket = '/expert/ticket';
}
