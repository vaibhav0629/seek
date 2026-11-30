import 'package:seek/features/chat/domain/entities/message.dart';
import 'package:seek/features/clubs/domain/club_permissions.dart';
import 'package:seek/features/clubs/domain/entities/club_member.dart';

/// Who may delete a chat message: the person who wrote it, or an admin of the club.
/// (Same rule as meets and tournaments: isCreatorOrClubAdmin, with the sender as "creator".)
/// System messages and messages that are already deleted cannot be deleted.
///
/// Like club_permissions.dart, this only decides what the app SHOWS.
/// The real lock is the Firestore security rules.
bool canDeleteMessage({
  required String? userId,
  required Message message,
  required List<ClubMember> clubMembers,
}) {
  if (message.isSystem || message.isDeleted) return false;
  return isCreatorOrClubAdmin(
    userId: userId,
    createdBy: message.senderId,
    clubMembers: clubMembers,
  );
}