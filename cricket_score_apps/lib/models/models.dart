import 'package:flutter/material.dart';

class Player {
  String name;
  String id;
  Player({required this.name, required this.id});
  @override
  bool operator ==(Object other) => identical(this, other) || other is Player && runtimeType == other.runtimeType && id == other.id;
  @override
  int get hashCode => id.hashCode;
}

class Batsman {
  String name;
  String id;
  int runs;
  int balls;
  int fours;
  int sixes;
  String dismissal;

  Batsman({required this.name, required this.id, this.runs = 0, this.balls = 0, this.fours = 0, this.sixes = 0, this.dismissal = "not out"});
}

class Bowler {
  String name;
  String id;
  int runs;
  int wickets;
  int balls;
  int maidens;

  Bowler({required this.name, required this.id, this.runs = 0, this.wickets = 0, this.balls = 0, this.maidens = 0});
}

class PlayerStat {
  String name;
  int matches = 0;
  int innings = 0;
  int notOuts = 0;
  int runs = 0;
  int balls = 0;
  int fours = 0;
  int sixes = 0;
  int hundreds = 0;
  int fifties = 0;
  int nineties = 0;
  int highestScore = 0;
   
  int wickets = 0;
  int runsConceded = 0;
  double oversBowled = 0.0; 
  int fourWickets = 0; 
   
  int bbWickets = 0;
  int bbRuns = 0;
   
  PlayerStat({required this.name});
}

class Tournament {
  String name;
  List<String> teams;
  List<TournamentMatch> matches;
  Map<String, TeamStats> teamStats;
  Map<String, PlayerStat> playerStats;

  Tournament({required this.name, required this.teams, required this.matches})
      : teamStats = {for (var team in teams) team: TeamStats(teamName: team)},
        playerStats = {};
}

class TeamStats {
  String teamName;
  int played = 0;
  int won = 0;
  int lost = 0;
  int tied = 0;
  int points = 0;

  TeamStats({required this.teamName});
}

class TournamentMatch {
  String id;
  String teamA;
  String teamB;
  DateTime dateTime;
  TimeOfDay time;
  String status; 
  String resultSummary; 
  MatchResultData? matchData;

  TournamentMatch({
    required this.id,
    required this.teamA, 
    required this.teamB, 
    required this.dateTime, 
    required this.time,
    this.status = 'Scheduled',
    this.resultSummary = '',
    this.matchData,
  });
}

class MatchResultData {
  final String winner; 
  final String margin;
  final List<Batsman> allBatsmen;
  final List<Bowler> allBowlers;
  final List<Player> fullSquad; 
  final InningsHistory? innings1;
  final InningsHistory? innings2;
  final String teamName1;
  final String teamName2;
  final String innings1Score;
  final String innings2Score;

  MatchResultData({
    required this.winner, 
    required this.margin, 
    required this.allBatsmen, 
    required this.allBowlers,
    required this.fullSquad,
    this.innings1,
    this.innings2,
    required this.teamName1,
    required this.teamName2,
    required this.innings1Score,
    required this.innings2Score,
  });
}

class InningsHistory {
  final String teamName;
  final int totalRuns;
  final int totalWickets;
  final String overs;
  final List<Batsman> batsmen;
  final List<Bowler> bowlers;
  final List<Player> squad;
  final int extras;

  InningsHistory({
    required this.teamName, 
    required this.totalRuns, 
    required this.totalWickets, 
    required this.overs, 
    required this.batsmen, 
    required this.bowlers, 
    required this.squad,
    required this.extras,
  });
}

class BallAction {
  final int runs;
  final int extras;
  final bool isWide;
  final bool isNoBall;
  final bool isWicket;
  final bool swapped;
  final bool overChanged;
  final Batsman strikerSnapshot;
  final Batsman nonStrikerSnapshot;
  final Bowler bowlerSnapshot;
  final int totalRunsSnapshot;
  final int totalWicketsSnapshot;
  final int matchBallsSnapshot;
  final int extrasSnapshot;
  final String historyItemSnapshot;
  final String? lastBowlerIdSnapshot;
  final Batsman? dismissedBatsman;

  BallAction({
    required this.runs, required this.extras, required this.isWide, required this.isNoBall, required this.isWicket,
    required this.swapped, required this.overChanged, required this.strikerSnapshot, required this.nonStrikerSnapshot,
    required this.bowlerSnapshot, required this.totalRunsSnapshot, required this.totalWicketsSnapshot,
    required this.matchBallsSnapshot, required this.extrasSnapshot, required this.historyItemSnapshot,
    required this.lastBowlerIdSnapshot, this.dismissedBatsman,
  });
}