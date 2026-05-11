import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_planner_app/core/errors/exceptions.dart';
import 'package:travel_planner_app/features/planning/data/models/plan_item_model.dart';

abstract interface class PlanItemRemoteDataSource {
  Stream<List<PlanItemModel>> watchItems(String tripId);
  Future<void> upsertItem(PlanItemModel item);
  Future<void> deleteItem(String tripId, String itemId);
}

class PlanItemRemoteDataSourceImpl implements PlanItemRemoteDataSource {
  const PlanItemRemoteDataSourceImpl(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _col(String tripId) =>
      _firestore
          .collection('sharedTrips')
          .doc(tripId)
          .collection('itineraryItems');

  @override
  Stream<List<PlanItemModel>> watchItems(String tripId) =>
      _col(tripId).orderBy('date').snapshots().map(
            (snap) => snap.docs
                .map((doc) =>
                    PlanItemModel.fromFirestore(doc.id, doc.data()))
                .toList(),
          );

  @override
  Future<void> upsertItem(PlanItemModel item) async {
    try {
      await _col(item.tripId).doc(item.id).set(item.toFirestore());
    } catch (e) {
      throw ServerException('Failed to sync itinerary item: $e');
    }
  }

  @override
  Future<void> deleteItem(String tripId, String itemId) async {
    try {
      await _col(tripId).doc(itemId).delete();
    } catch (e) {
      throw ServerException('Failed to delete remote itinerary item: $e');
    }
  }
}
