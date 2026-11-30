import 'package:seek/features/scoring/domain/entities/game_match.dart';

/// Returns the matches to save after [finished] ends: the match itself and
/// the next match with the winner filled in.
/// On a draw or when there is no nextMatchId, only the match itself is returned.
List<GameMatch> advanceWinner({
  required GameMatch finished,
  required List<GameMatch> allMatches,
}) {
  final winnerSide = finished.winner;
  final nextId = finished.nextMatchId;
  final nextSide = finished.nextMatchSide;
  if (winnerSide == null || nextId == null || nextSide == null) {
    return [finished];
  }

  final winnerTeam = winnerSide == TeamSide.a ? finished.teamA : finished.teamB;
  final idx = allMatches.indexWhere((m) => m.id == nextId);
  if (idx == -1) return [finished];

  final next = allMatches[idx];
  final updatedNext = next.copyWith(
    teamA: nextSide == TeamSide.a ? winnerTeam : next.teamA,
    teamB: nextSide == TeamSide.b ? winnerTeam : next.teamB,
  );
  return [finished, updatedNext];
}
