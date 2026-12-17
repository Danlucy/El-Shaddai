import 'package:constants/constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase/firebase.dart';
import 'package:fpdart/fpdart.dart';
import 'package:models/models.dart';
import 'package:util/util.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'participation_history_repository.g.dart';

@riverpod
ParticipationHistoryRepository participationHistoryRepository(Ref ref) {
  return ParticipationHistoryRepository(
    firestore: ref.watch(firestoreProvider),
    functions: FirebaseFunctions.instanceFor(region: 'asia-southeast1'),
  );
}

class HistoryPage<T> {
  const HistoryPage(this.items, this.cursor, this.hasMore);
  final List<T> items;
  final DocumentSnapshot<Map<String, dynamic>>? cursor;
  final bool hasMore;
}

class ParticipationHistoryRepository {
  ParticipationHistoryRepository({
    required FirebaseFirestore firestore,
    required FirebaseFunctions functions,
  }) : _firestore = firestore,
       _functions = functions;

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;
  static const pageSize = 30;

  DocumentReference<Map<String, dynamic>> _org(String organizationId) =>
      _firestore
          .collection(FirebaseConstants.churchesCollection)
          .doc(organizationId);

  String newRequestId() =>
      _firestore.collection(FirebaseConstants.participantsCollection).doc().id;

  Future<String> userName(String userId) async {
    final doc = await _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(userId)
        .get(const GetOptions(source: Source.server));
    final data = doc.data();
    return (data?['lastName'] as String?) ??
        (data?['name'] as String?) ??
        'Deleted user';
  }

  FutureEither<void> setParticipation({
    required String organizationId,
    required String bookingId,
    required bool joined,
    required String requestId,
  }) async {
    try {
      await _functions.httpsCallable('setBookingParticipation').call({
        'organizationId': organizationId,
        'bookingId': bookingId,
        'joined': joined,
        'requestId': requestId,
      });
      return right(null);
    } on FirebaseFunctionsException catch (error) {
      return left(
        Failure(error.message ?? 'Participation could not be saved.'),
      );
    } catch (_) {
      return left(Failure('Participation could not be saved. Please retry.'));
    }
  }

  Future<DateTime?> trackingStartedAt(String organizationId) async {
    final snapshot = await _org(organizationId)
        .collection(FirebaseConstants.systemCollection)
        .doc(FirebaseConstants.participationHistoryDocument)
        .get(const GetOptions(source: Source.server));
    return (snapshot.data()?['startedAt'] as Timestamp?)?.toDate();
  }

  Future<BookingHistorySnapshotModel?> currentBooking(
    String organizationId,
    String bookingId,
  ) async {
    final doc = await _org(organizationId)
        .collection(FirebaseConstants.bookingsCollection)
        .doc(bookingId)
        .get(const GetOptions(source: Source.server));
    if (!doc.exists) return null;
    final booking = BookingModel.fromJson({...doc.data()!, 'id': doc.id});
    final address = booking.location.address;
    final online = booking.location.web?.isNotEmpty ?? false;
    return BookingHistorySnapshotModel(
      title: booking.title,
      host: booking.host,
      startsAt: booking.timeRange.start,
      endsAt: booking.timeRange.end,
      venue: [
        if (address != null && address.isNotEmpty) address,
        if (online) 'Online',
      ].join(' · '),
    );
  }

  Future<HistoryPage<ParticipationSummaryModel>> userBookings({
    required String organizationId,
    required String userId,
    DocumentSnapshot<Map<String, dynamic>>? after,
  }) => _page(
    _org(organizationId)
        .collection(FirebaseConstants.participationSummariesCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('lastActivityAt', descending: true),
    after,
    ParticipationSummaryModel.fromJson,
  );

  Future<HistoryPage<ParticipationEventModel>> events({
    required String organizationId,
    String? userId,
    String? bookingId,
    DocumentSnapshot<Map<String, dynamic>>? after,
  }) {
    assert(userId != null || bookingId != null);
    Query<Map<String, dynamic>> query = _org(
      organizationId,
    ).collection(FirebaseConstants.participationEventsCollection);
    if (userId != null) query = query.where('userId', isEqualTo: userId);
    if (bookingId != null)
      query = query.where('bookingId', isEqualTo: bookingId);
    return _page(
      query.orderBy('occurredAt', descending: true),
      after,
      ParticipationEventModel.fromJson,
    );
  }

  Future<HistoryPage<T>> _page<T>(
    Query<Map<String, dynamic>> query,
    DocumentSnapshot<Map<String, dynamic>>? after,
    T Function(Map<String, dynamic>) decode,
  ) async {
    query = query.orderBy(FieldPath.documentId, descending: true);
    if (after != null) query = query.startAfterDocument(after);
    // Fetch one extra document so an exact page never offers an empty next page.
    final result = await query
        .limit(pageSize + 1)
        .get(const GetOptions(source: Source.server));
    final docs = result.docs.take(pageSize).toList();
    return HistoryPage(
      docs.map((doc) => decode({...doc.data(), 'id': doc.id})).toList(),
      docs.isEmpty ? null : docs.last,
      result.docs.length > pageSize,
    );
  }
}
