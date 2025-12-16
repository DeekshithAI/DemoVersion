class ApiEndpoints {
  /// Backend API Configuration
  static const String serverIP = '10.94.30.58'; // Updated IP
  static const String backendPort = '8000'; // Single unified backend

  static String get baseUrl {
    return 'http://$serverIP:$backendPort';
  }

  static String get chatbotUrl {
    return 'http://$serverIP:$backendPort';
  }

  // ML/Analysis Endpoints
  static const String topviewAnalyze = '/topview/analyze';
  static const String sideviewAnalyze = '/sideview/analyze';
  static const String sideviewAnalyzeVideo = '/sideview/analyze-video';

  // ML prediction endpoint (image analyze)
  static const String predict = '/sideview/analyze';

  // Chat Endpoints
  static const String chatLLM = '/chat/llm';
  static const String chatHistory = '/chat/history';

  // Expert Endpoints
  static const String expertTicket = '/expert/ticket';

  // Health Check
  static const String health = '/health';
}
