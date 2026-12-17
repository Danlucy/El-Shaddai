import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:constants/constants.dart';
import 'package:firebase/firebase.dart';
import 'package:models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'participant_repository.g.dart';

@riverpod
ParticipantRepository participantRepository(Ref ref) {
  return ParticipantRepository(firestore: ref.watch(firestoreProvider));
}

class ParticipantRepository {
  final FirebaseFirestore _firestore;

  ParticipantRepository({required FirebaseFirestore firestore})
    : _firestore = firestore;

  CollectionReference get _participant =>
      _firestore.collection(FirebaseConstants.participantsCollection);

  /// Fetches all participants for a given booking and returns a list of `UserModel`.
  Stream<List<UserModel>> getAllParticipants(String bookingId) {
    return _participant.doc(bookingId).snapshots().asyncMap((snapshot) async {
      if (!snapshot.exists) return [];

      final data = snapshot.data() as Map<String, dynamic>;
      final List participantsData = data['participantsId'] ?? [];

      if (participantsData.isEmpty) return [];

      final userIds = participantsData.map((p) => p['userId']).toList();

      // Fetch all users in a single query
      final userSnapshots = await _firestore
          .collection(FirebaseConstants.usersCollection)
          .where(FieldPath.documentId, whereIn: userIds)
          .get();

      return userSnapshots.docs
          .map((doc) => UserModel.fromJson(doc.data()))
          .toList();
    });
  }

  /// Checks if a participant already exists in a given booking.
  /// Checks if a participant already exists in a given booking.
  Future<bool> checkIfParticipantExists(
    String bookingId,
    String participantId,
  ) async {
    try {
      // Fetch the document for the given bookingId
      final snapshot = await _participant.doc(bookingId).get();

      if (snapshot.exists) {
        // Cast snapshot data to a Map<String, dynamic>
        final data = snapshot.data() as Map<String, dynamic>;

        // Extract the list of participant data
        final List participantsData = data['participantsId'] ?? [];

        // Check if the participant ID exists
        return participantsData.any((participant) {
          if (participant is Map<String, dynamic>) {
            return participant['userId'] == participantId;
          }
          return false; // Ensure we handle invalid data gracefully
        });
      }

      return false; // Booking document doesn't exist
    } catch (e) {
      print('Error checking participant existence: $e');
      throw Exception('Failed to check participant existence');
    }
  }
}
