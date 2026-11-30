class FirestoreConstants {
  // Top‑level collections
  static const String users = 'users';

  // Sub‑collections under a user document
  static const String notes = 'notes';
  static const String tasks = 'tasks';
  static const String calendar = 'calendar';
  static const String chat = 'chat_history';
  static const String documents = 'documents';
  static const String notifications = 'notifications';
  static const String health = 'health';
  static const String finance = 'finance';
  static const String government = 'government_docs';
  static const String learning = 'learning';
  static const String travel = 'travel_trips';
  static const String workspace = 'workspace';
  static const String family = 'family';
  static const String kids = 'kids';
  static const String senior_care = 'senior_care';

  // Common field names for soft‑delete and audit
  static const String createdAt = 'createdAt';
  static const String isDeleted = 'isDeleted';
  static const String updatedAt = 'updatedAt';
  static const String createdBy = 'createdBy';
  static const String updatedBy = 'updatedBy';
  static const String deletedAt = 'deletedAt';
  static const String deletedBy = 'deletedBy';
}
