import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_planner_app/core/errors/exceptions.dart';
import 'package:travel_planner_app/features/trips/data/models/trip_model.dart';

// Firestore path: trips/{userId}/userTrips/{tripId}

abstract interface class TripRemoteDataSource {
  Future<List<TripModel>> getTrips(String userId);
  Future<TripModel?> getTripById(String userId, String tripId);
  Future<void> upsertTrip(String userId, TripModel model);
  Future<void> deleteTrip(String userId, String tripId);
  Future<void> setShared(String userId, String tripId, {required bool isShared});
}

class TripRemoteDataSourceImpl implements TripRemoteDataSource {
  TripRemoteDataSourceImpl(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _col(String userId) =>
      _firestore.collection('trips').doc(userId).collection('userTrips');

  @override
  Future<List<TripModel>> getTrips(String userId) async {
    try {
      final snap = await _col(userId)
          .orderBy('startDate')
          .get(const GetOptions(source: Source.serverAndCache));
      return snap.docs
          .map((d) => TripModel.fromFirestore(d.id, d.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore error');
    }
  }

  @override
  Future<TripModel?> getTripById(String userId, String tripId) async {
    try {
      final doc = await _col(userId).doc(tripId).get();
      if (!doc.exists) return null;
      return TripModel.fromFirestore(doc.id, doc.data()!);
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore error');
    }
  }

  @override
  Future<void> upsertTrip(String userId, TripModel model) async {
    try {
      await _col(userId).doc(model.id).set(model.toFirestore());
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore error');
    }
  }

  @override
  Future<void> deleteTrip(String userId, String tripId) async {
    try {
      await _col(userId).doc(tripId).delete();
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore error');
    }
  }

  @override
  Future<void> setShared(
    String userId,
    String tripId, {
    required bool isShared,
  }) async {
    try {
      await _col(userId).doc(tripId).update({'isShared': isShared});
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore error');
    }
  }
}
