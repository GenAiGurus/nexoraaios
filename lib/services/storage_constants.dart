class StorageConstants {
  // Maximum file size in bytes (e.g., 100 MB)
  static const int maxFileSize = 100 * 1024 * 1024;

  // Allowed MIME types per category
  static const Map<String, List<String>> allowedMimeTypes = {
    'image': ['image/png', 'image/jpeg', 'image/jpg', 'image/gif', 'image/webp'],
    'pdf': ['application/pdf'],
    'docx': ['application/vnd.openxmlformats-officedocument.wordprocessingml.document'],
    'txt': ['text/plain'],
    'excel': ['application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'],
    'idProof': ['application/pdf', 'image/png', 'image/jpeg'],
    'resume': ['application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'],
    'presentation': ['application/vnd.openxmlformats-officedocument.presentationml.presentation'],
    'prescription': ['application/pdf', 'image/png', 'image/jpeg'],
    'insurance': ['application/pdf', 'image/png', 'image/jpeg'],
    'government': ['application/pdf', 'image/png', 'image/jpeg'],
    'profilePhoto': ['image/png', 'image/jpeg'],
    'video': ['video/mp4', 'video/webm', 'video/quicktime'],
    'audio': ['audio/mpeg', 'audio/mp4', 'audio/wav', 'audio/ogg'],
    'zip': ['application/zip', 'application/x-zip-compressed'],
  };

  // Helper to verify MIME type
  static bool isAllowed(String category, String mime) {
    final allowed = allowedMimeTypes[category];
    return allowed != null && allowed.contains(mime);
  }
}
