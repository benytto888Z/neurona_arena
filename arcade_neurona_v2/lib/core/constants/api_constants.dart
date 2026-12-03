class ApiConstants {
  static const String baseUrl = 'http://192.168.100.34:8000/api';

  // Upload
  static const String uploadImage = '/upload/image';
  static const String uploadAudio = '/upload/audio';
  static const String deleteUpload = '/upload/media';
  static const String quizMedia = '/quizzes/:quizId/media';

  // Timeouts
  static const int connectTimeout = 30000; // 30s
  static const int receiveTimeout = 30000;

  static String quizMediaPath(String quizId) => quizMedia.replaceFirst(':quizId', quizId);
}