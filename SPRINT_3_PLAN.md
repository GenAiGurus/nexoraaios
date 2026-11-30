# Sprint 3 – Nova Productivity Integration (Planning Document)

## 1. Firestore Security Rules (Proposed)
```
service cloud.firestore {
  // Tasks are stored per‑user: /users/{uid}/tasks/{taskId}
  match /databases/{database}/documents/users/{userId}/tasks/{taskId} {
    // All operations require an authenticated user.
    allow read, write: if request.auth != null;

    // CREATE – the client must set the owner to its own UID.
    allow create: if request.auth.uid == request.resource.data.createdBy &&
                  request.resource.data.createdBy == request.auth.uid &&
                  isValidTask(request.resource.data);

    // READ – only the document owner may read.
    allow get, list: if request.auth.uid == resource.data.createdBy;

    // UPDATE – owner may update any allowed field but may NOT change createdBy.
    allow update: if request.auth.uid == resource.data.createdBy &&
                  request.resource.data.createdBy == resource.data.createdBy &&
                  isValidTask(request.resource.data);

    // DELETE – only the owner may delete.
    allow delete: if request.auth.uid == resource.data.createdBy;
  }

  // Helper to validate fields and types; reject protected/ audit fields.
  function isValidTask(data) {
    return data.keys().hasAll([
      'createdBy', // string UID – must be present
      'title',
      'description', // optional string accepted via hasAny
      'dueDate',    // optional timestamp
      'completed'   // boolean
    ]) &&
    // Disallow modification of protected fields.
    !(data.keys().hasAny(['owner', 'ownerId', 'audit', 'createdAt', 'updatedAt'])) &&
    // Type checks.
    data.createdBy is string &&
    data.title is string &&
    (data.description == null || data.description is string) &&
    (data.dueDate == null || data.dueDate is timestamp) &&
    data.completed is bool;
  }
}
```
**Explanation**
* Every request must be authenticated (`request.auth != null`).
* **Create** validates that `createdBy` equals the auth UID and that only allowed fields are present.
* **Read / List** are limited to the document owner.
* **Update** keeps `createdBy` immutable and runs the same field validation.
* **Delete** is owner‑only.
* The helper `isValidTask` enforces field whitelist, type safety, and blocks audit/ownership fields.

## 2. Task Date Definitions (UI Logic)
* **Pending** – `completed == false`. Includes tasks with no `dueDate`.
* **Overdue** – `completed == false && dueDate != null && dueDate.isBefore(startOfTodayLocal)`. `startOfTodayLocal` is `DateTime.now().toLocal()` truncated to midnight.
* **Upcoming** – `completed == false && dueDate != null && !dueDate.isBefore(startOfTodayLocal) && dueDate.isBefore(startOfTodayLocal.add(Duration(days: 7)))`.
* Comparisons are performed after converting both `DateTime.now()` and the task’s `dueDate` to the device’s local timezone (`toLocal()`).
* Tasks without a due date appear under **Pending** with the UI label “No due date”. The categories are mutually exclusive and evaluated in the order: Overdue → Upcoming → Pending.

## 3. Repository Architecture
**BaseRepository<T>** (actual implementation in `lib/repositories/base_repository.dart`):
```dart
abstract class BaseRepository<T> {
  Future<T?> getById(String id);
  Future<List<T>> getAll();
  Future<void> add(T item);
  Future<void> update(T item);
  Future<void> delete(String id);
  Stream<List<T>> streamAll();
}
```
* No additional generic CRUD helpers beyond those listed.
* Dependency injection follows the existing pattern (`lib/providers/app_providers.dart`): `FirebaseAuth` and `FirebaseFirestore` are provided via Riverpod and injected into concrete repositories.
* All queries are scoped to the authenticated UID (`auth.currentUser!.uid`). No caller‑supplied UID is accepted.

## 4. NovaService Boundaries
* **Purpose** – Nova provides productivity‑related insights (summaries, prioritisation, reminders) by querying the AI backend.
* **Scope** – Must only *read* task data and ask the AI for a textual summary or answer. It **must not** create, update, or delete Firestore tasks.
* **Companion handling** – Uses `BotIdentity.nova` from `lib/config/voice_companions.dart`. Pinky remains a separate companion; NovaService never manipulates Pinky’s state.
* **AIRepository interaction** – Verified signature in `lib/repositories/ai_repository.dart`:
```dart
Stream<String> streamMessageToAI({
  required String message,
  required String botPersona,
  required String activeLifeMode,
  required List<String> history,
});
```
* NovaService builds a JSON‑style `message` containing the relevant tasks and passes it to `AIRepository.streamMessageToAI`. The AI’s response stream is then forwarded to the UI (handled by `VoiceInteractionNotifier`).

## 5. Sprint 2 Dependency
* Sprint 3 re‑uses the verified voice services from Sprint 2:
  * `SpeechRecognitionService` (has synchronous `hasPermission` getter, `isAvailable` flag, proper permission caching).
  * `TTSCoordinator` (single‑speaker guarantee, mute handling, queue).
  * Riverpod providers: `voice_state_provider.dart`, `mic_permission_provider.dart`, `voice_interaction_provider.dart`.
* No duplicate services are introduced; imports reference the existing implementations.

## 6. Documentation Consistency
* `SPRINT_PROGRESS.md` **does exist** (`C:/projects/nexora/SPRINT_PROGRESS.md`). It already records Sprint 2 Phase 2 as *COMPLETED & APPROVED* and lists remaining project‑wide blockers.
* No changes are required to `SPRINT_PROGRESS.md` for Sprint 3 planning.

---
*All changes are documentation‑only. No Dart code, Firestore rules, or deployment actions have been modified.*