import 'package:seek/features/competitions/domain/entities/competition.dart';
import 'package:seek/features/scoring/domain/entities/game_match.dart';

/// Returns the champion ID from the final match of a single-elimination bracket.
String? championFromBracket(List<GameMatch> matches) {
  if (matches.isEmpty) return null;
  final maxRound = matches.map((m) => m.round).reduce((a, b) => a > b ? a : b);
  final finals = matches
      .where((m) => m.round == maxRound)
      .toList()
    ..sort((a, b) => a.position.compareTo(b.position));
  if (finals.isEmpty) return null;
  final fin = finals.first;
  final side = fin.winner;
  if (side == null) return null;
  final team = side == TeamSide.a ? fin.teamA : fin.teamB;
  return team.isNotEmpty ? team.first : null;
}

bool isBracketComplete(List<GameMatch> matches) {
  if (matches.isEmpty) return false;
  final maxRound = matches.map((m) => m.round).reduce((a, b) => a > b ? a : b);
  final fin = matches.where((m) => m.round == maxRound).toList();
  return fin.isNotEmpty &&
      fin.every((m) => m.status == MatchStatus.finished && m.winner != null);
}

/// After a score is recorded, returns an updated competition when complete.
Competition? competitionAfterBracketScore({
  required Competition competition,
  required List<GameMatch> matches,
}) {
  if (competition.format != CompetitionFormat.singleElimination) return null;
  if (competition.status == CompetitionStatus.finished) return null;
  if (!isBracketComplete(matches)) return null;
  final champ = championFromBracket(matches);
  if (champ == null) return null;
  return competition.copyWith(
    status: CompetitionStatus.finished,
    championId: champ,
  );
}

/// Marks a round-robin competition finished when every match has a winner.
Competition? competitionAfterRoundRobinComplete({
  required Competition competition,
  required List<GameMatch> matches,
}) {
  if (competition.format != CompetitionFormat.roundRobin) return null;
  if (competition.status == CompetitionStatus.finished) return null;
  if (matches.isEmpty) return null;
  final allDone = matches.every(
    (m) => m.status == MatchStatus.finished && m.winner != null,
  );
  if (!allDone) return null;
  return competition.copyWith(status: CompetitionStatus.finished);
}
