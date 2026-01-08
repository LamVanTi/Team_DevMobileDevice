import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_model.dart';

class RoomService {
  final CollectionReference _roomRef =
  FirebaseFirestore.instance.collection('rooms');

  // ================= ADD ROOM =================
  Future<void> addRoom(Room room) async {
    await _roomRef.add(room.toMap());
  }

  // ================= GET ALL ROOMS =================
  Stream<List<Room>> getRooms() {
    return _roomRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map(
            (doc) => Room.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        ),
      )
          .toList(),
    );
  }

  // ================= GET ROOMS BY OWNER =================
  Stream<List<Room>> getRoomsByOwner(String ownerId) {
    return _roomRef
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map(
            (doc) => Room.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        ),
      )
          .toList(),
    );
  }
}
