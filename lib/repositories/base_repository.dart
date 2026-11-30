// lib/repositories/base_repository.dart
// Generic repository abstraction used throughout NEXORA.
// It provides the CRUD signatures that concrete repositories can use via composition.

import 'package:cloud_firestore/cloud_firestore.dart';

typedef FromMap<T> = T Function(Map<String, dynamic> data, String docId);
typedef ToMap<T> = Map<String, dynamic> Function(T model);
typedef CollectionPathBuilder = String Function(String uid);

class BaseRepository<T> {
  final CollectionPathBuilder collectionPathBuilder;
  final FromMap<T> fromMap;
  final ToMap<T> toMap;

  BaseRepository({
    required this.collectionPathBuilder,
    required this.fromMap,
    required this.toMap,
  });

  /// Create a new document and return its generated id.
  Future<String> create(String uid, T entity) async {
    final coll = FirebaseFirestore.instance.collection(collectionPathBuilder(uid));
    final docRef = await coll.add(toMap(entity));
    return docRef.id;
  }

  /// Retrieve a document by its id.
  Future<T?> read(String uid, String id) async {
    final doc = await FirebaseFirestore.instance
        .collection(collectionPathBuilder(uid))
        .doc(id)
        .get();
    if (!doc.exists) return null;
    return fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  /// Update an existing document.
  Future<void> update(String uid, String id, T entity) async {
    await FirebaseFirestore.instance
        .collection(collectionPathBuilder(uid))
        .doc(id)
        .set(toMap(entity), SetOptions(merge: true));
  }

  /// Delete a document.
  Future<void> delete(String uid, String id) async {
    await FirebaseFirestore.instance
        .collection(collectionPathBuilder(uid))
        .doc(id)
        .delete();
  }

  /// Save entity: create if no id, else update.
  Future<void> save(String uid, T entity, {String? id}) async {
    if (id == null || id.isEmpty) {
      await create(uid, entity);
    } else {
      await update(uid, id, entity);
    }
  }

  /// Stream all documents in the collection, optionally ordered.
  Stream<List<T>> streamAll(String uid, {String orderBy = 'updatedAt', bool descending = true}) {
    Query query = FirebaseFirestore.instance
        .collection(collectionPathBuilder(uid))
        .orderBy(orderBy, descending: descending);
    return query.snapshots()
        .map((snap) => snap.docs
            .map((doc) => fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  /// Fetch a paginated page – used by FirestoreService helper.
  Future<List<T>> fetchPage(String uid, {DocumentSnapshot? startAfter, int limit = 20, String orderBy = 'updatedAt', bool descending = true}) async {
    Query query = FirebaseFirestore.instance
        .collection(collectionPathBuilder(uid))
        .orderBy(orderBy, descending: descending)
        .limit(limit);
    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }
    final snap = await query.get();
    return snap.docs
        .map((doc) => fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }
}
