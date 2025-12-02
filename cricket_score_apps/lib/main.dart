import 'package:flutter/material.dart';

// --- GLOBAL DATA ---
List<Tournament> globalTournaments = [];

void main() {
  runApp(const CricketScorerApp());
}

class CricketScorerApp extends StatelessWidget {
  const CricketScorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pro Cricket Scorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF00695C),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00695C),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// --- EXTENSIONS ---

extension PlayerStatMetrics on PlayerStat {
  double get avg {
    int timesDismissed = innings - notOuts;
    if (timesDismissed == 0) return runs.toDouble();
    return runs / timesDismissed;
  }

  double get sr => balls > 0 ? (runs / balls) * 100 : 0.0;
  double get econ => oversBowled > 0 ? runsConceded / oversBowled : 0.0;
  double get bowlSr => wickets > 0 ? (oversBowled * 6) / wickets : 0.0;
  double get bowlAvg => wickets > 0 ? runsConceded / wickets : 0.0;
  String get bestBowling => "$bbWickets/$bbRuns";
}

extension BatsmanLogic on Batsman {
  String get sr {
    if (balls == 0) return "0.0";
    return ((runs / balls) * 100).toStringAsFixed(1);
  }

  Batsman clone() {
    return Batsman(
      name: name, id: id, runs: runs, balls: balls, fours: fours, sixes: sixes, dismissal: dismissal,
    );
  }
}

extension BowlerLogic on Bowler {
  String get oversDisplay => '${balls ~/ 6}.${balls % 6}';

  Bowler clone() {
    return Bowler(
      name: name, id: id, runs: runs, wickets: wickets, balls: balls, maidens: maidens,
    );
  }
}

extension MatchUtils on TournamentMatch {
  bool get isCompleted => status == 'Completed';
}

// --- MODELS ---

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

// --- HOME SCREEN ---

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cricket Scorer Pro"),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildMenuCard(
              context, 
              "Quick Match", 
              Icons.sports_cricket, 
              Colors.orange, 
              () => Navigator.push(context, MaterialPageRoute(builder: (context) => const StartMatchScreen()))
            ),
            const SizedBox(height: 20),
            _buildMenuCard(
              context, 
              "Tournament Mode", 
              Icons.emoji_events, 
              Colors.teal, 
              () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TournamentHomeScreen()))
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 280,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.8), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 48, color: Colors.white),
              const SizedBox(height: 16),
              Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

// --- TOURNAMENT SCREENS ---

class TournamentHomeScreen extends StatefulWidget {
  const TournamentHomeScreen({super.key});

  @override
  State<TournamentHomeScreen> createState() => _TournamentHomeScreenState();
}

class _TournamentHomeScreenState extends State<TournamentHomeScreen> {
  void _showCreateTournamentDialog() {
    TextEditingController nameCtrl = TextEditingController();
    int numberOfTeams = 2;
    List<TextEditingController> teamControllers = [TextEditingController(), TextEditingController()];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Create Tournament"),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Tournament Name")),
                    const SizedBox(height: 16),
                    Row(children: [
                      const Text("Number of Teams: "),
                      DropdownButton<int>(
                        value: numberOfTeams,
                        items: List.generate(15, (index) => index + 2).map((e) => DropdownMenuItem(value: e, child: Text("$e"))).toList(),
                        onChanged: (val) {
                          setStateDialog(() {
                            numberOfTeams = val!;
                            if (teamControllers.length < numberOfTeams) {
                              for (int i = teamControllers.length; i < numberOfTeams; i++) teamControllers.add(TextEditingController());
                            } else {
                              teamControllers = teamControllers.sublist(0, numberOfTeams);
                            }
                          });
                        },
                      ),
                    ]),
                    const SizedBox(height: 10),
                    ...List.generate(numberOfTeams, (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: TextField(controller: teamControllers[index], decoration: InputDecoration(labelText: "Team ${index + 1} Name", isDense: true)),
                    )),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
              ElevatedButton(
                onPressed: () {
                  if (nameCtrl.text.isNotEmpty && teamControllers.every((c) => c.text.isNotEmpty)) {
                    setState(() {
                      globalTournaments.add(Tournament(name: nameCtrl.text, teams: teamControllers.map((c) => c.text).toList(), matches: []));
                    });
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
                  }
                },
                child: const Text("CREATE"),
              )
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tournaments"), backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white),
      body: globalTournaments.isEmpty 
        ? Center(child: Text("No tournaments yet. Create one!", style: TextStyle(color: Colors.grey[600])))
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: globalTournaments.length,
            itemBuilder: (context, index) => _buildTournamentItem(context, globalTournaments[index]),
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateTournamentDialog, icon: const Icon(Icons.add), label: const Text("Create"), backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildTournamentItem(BuildContext context, Tournament tournament) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: Color(0xFFE0F2F1), child: Icon(Icons.emoji_events, color: Color(0xFF00695C))),
        title: Text(tournament.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("${tournament.teams.length} Teams • ${tournament.matches.length} Matches"),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => TournamentDashboard(tournament: tournament))),
      ),
    );
  }
}

class TournamentDashboard extends StatefulWidget {
  final Tournament tournament;
  const TournamentDashboard({super.key, required this.tournament});

  @override
  State<TournamentDashboard> createState() => _TournamentDashboardState();
}

class _TournamentDashboardState extends State<TournamentDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void _scheduleMatchDialog() {
    String? teamA;
    String? teamB;
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setStateDialog) {
        return AlertDialog(
          title: const Text("Schedule Match"),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: "Team A"), value: teamA, items: widget.tournament.teams.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (val) => setStateDialog(() => teamA = val)),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: "Team B"), value: teamB, items: widget.tournament.teams.where((t) => t != teamA).map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (val) => setStateDialog(() => teamB = val)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: TextButton.icon(icon: const Icon(Icons.calendar_today), label: Text("${selectedDate.day}/${selectedDate.month}"), onPressed: () async { final picked = await showDatePicker(context: context, initialDate: selectedDate, firstDate: DateTime(2020), lastDate: DateTime(2030)); if (picked != null) setStateDialog(() => selectedDate = picked); })),
              Expanded(child: TextButton.icon(icon: const Icon(Icons.access_time), label: Text(selectedTime.format(context)), onPressed: () async { final picked = await showTimePicker(context: context, initialTime: selectedTime); if (picked != null) setStateDialog(() => selectedTime = picked); })),
            ])
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
            ElevatedButton(
              onPressed: () {
                if (teamA != null && teamB != null) {
                  setState(() {
                    widget.tournament.matches.add(TournamentMatch(id: DateTime.now().millisecondsSinceEpoch.toString(), teamA: teamA!, teamB: teamB!, dateTime: selectedDate, time: selectedTime));
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text("SCHEDULE"),
            )
          ],
        );
      }),
    );
  }

  void _onMatchCompleted(TournamentMatch match, MatchResultData result) {
    if (match.isCompleted) return;

    setState(() {
      match.status = 'Completed';
      match.resultSummary = result.margin;
      match.matchData = result;

      widget.tournament.teamStats[match.teamA]?.played++;
      widget.tournament.teamStats[match.teamB]?.played++;

      if (result.winner == "Tie") {
        widget.tournament.teamStats[match.teamA]?.tied++;
        widget.tournament.teamStats[match.teamB]?.tied++;
        widget.tournament.teamStats[match.teamA]?.points++;
        widget.tournament.teamStats[match.teamB]?.points++;
      } else {
        String winnerKey = result.winner;
        String loserKey = (winnerKey == match.teamA) ? match.teamB : match.teamA;
        if (widget.tournament.teamStats.containsKey(winnerKey)) {
          widget.tournament.teamStats[winnerKey]?.won++;
          widget.tournament.teamStats[winnerKey]?.points += 2;
        }
        if (widget.tournament.teamStats.containsKey(loserKey)) {
          widget.tournament.teamStats[loserKey]?.lost++;
        }
      }

      Set<String> uniquePlayers = {};
      for (var bat in result.allBatsmen) uniquePlayers.add(bat.name);
      for (var bowl in result.allBowlers) uniquePlayers.add(bowl.name);

      for (var name in uniquePlayers) {
        if (!widget.tournament.playerStats.containsKey(name)) {
          widget.tournament.playerStats[name] = PlayerStat(name: name);
        }
        widget.tournament.playerStats[name]!.matches++;
      }

      for (var bat in result.allBatsmen) {
        var stat = widget.tournament.playerStats[bat.name]!;
        if(bat.balls > 0 || bat.dismissal != "not out") stat.innings++;
        if(bat.dismissal == "not out") stat.notOuts++;
        stat.runs += bat.runs;
        stat.balls += bat.balls;
        stat.fours += bat.fours;
        stat.sixes += bat.sixes;
        if(bat.runs >= 100) stat.hundreds++; else if(bat.runs >= 50) stat.fifties++;
        if(bat.runs >= 90 && bat.runs < 100) stat.nineties++;
        if(bat.runs > stat.highestScore) stat.highestScore = bat.runs;
      }

      for (var bowl in result.allBowlers) {
        var stat = widget.tournament.playerStats[bowl.name]!;
        stat.wickets += bowl.wickets;
        stat.runsConceded += bowl.runs;
        double overs = bowl.balls / 6.0;
        stat.oversBowled += overs;
        if(bowl.wickets >= 4) stat.fourWickets++;
        if (stat.bbWickets < bowl.wickets || (stat.bbWickets == bowl.wickets && stat.bbRuns > bowl.runs)) {
           stat.bbWickets = bowl.wickets; stat.bbRuns = bowl.runs;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.tournament.name), backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white, bottom: TabBar(controller: _tabController, indicatorColor: Colors.white, labelColor: Colors.white, unselectedLabelColor: Colors.white70, tabs: const [Tab(text: "SCHEDULE"), Tab(text: "POINTS"), Tab(text: "STATS")])),
      body: TabBarView(controller: _tabController, children: [_buildScheduleTab(), _buildPointsTable(), TournamentStatsScreen(tournament: widget.tournament)]),
      floatingActionButton: FloatingActionButton(onPressed: _scheduleMatchDialog, backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white, child: const Icon(Icons.add)),
    );
  }

  Widget _buildScheduleTab() {
    if (widget.tournament.matches.isEmpty) return const Center(child: Text("No matches scheduled.\nTap + to add.", style: TextStyle(color: Colors.grey)));
    return ListView.builder(
      itemCount: widget.tournament.matches.length,
      padding: const EdgeInsets.all(12),
      itemBuilder: (context, index) {
        final match = widget.tournament.matches[index];
        return InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MatchDetailScreen(match: match))),
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: match.isCompleted ? Colors.grey.shade100 : Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text("${match.dateTime.day}/${match.dateTime.month} • ${match.time.format(context)}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Expanded(child: Text(match.teamA, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.teal.withOpacity(0.1), borderRadius: BorderRadius.circular(4)), child: Text("VS", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.teal.shade800))),
                    Expanded(child: Text(match.teamB, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                  ]),
                  if (match.isCompleted) Padding(padding: const EdgeInsets.only(top: 8.0), child: Text(match.resultSummary, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
                  if (!match.isCompleted) ...[
                    const Divider(),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => StartMatchScreen(
                          initialTeamA: match.teamA, initialTeamB: match.teamB,
                          onMatchComplete: (result) => _onMatchCompleted(match, result),
                        )));
                      },
                      child: const Text("START SCORING"),
                    )
                  ]
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPointsTable() {
    var statsList = widget.tournament.teamStats.values.toList();
    statsList.sort((a, b) => b.points.compareTo(a.points));
    return SingleChildScrollView(
      child: DataTable(
        columnSpacing: 20,
        columns: const [DataColumn(label: Text("Team")), DataColumn(label: Text("P")), DataColumn(label: Text("W")), DataColumn(label: Text("L")), DataColumn(label: Text("Pts"))],
        rows: statsList.map((stat) => DataRow(cells: [
          DataCell(Text(stat.teamName, style: const TextStyle(fontWeight: FontWeight.bold))),
          DataCell(Text("${stat.played}")),
          DataCell(Text("${stat.won}")),
          DataCell(Text("${stat.lost}")),
          DataCell(Text("${stat.points}", style: const TextStyle(fontWeight: FontWeight.bold))),
        ])).toList(),
      ),
    );
  }
}

// --- MATCH DETAIL SCREEN ---
class MatchDetailScreen extends StatelessWidget {
  final TournamentMatch match;
  const MatchDetailScreen({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final data = match.matchData;
    if (data == null) return Scaffold(appBar: AppBar(title: const Text("Match Details")), body: const Center(child: Text("Match not started")));

    return Scaffold(
      appBar: AppBar(title: Text("${match.teamA} vs ${match.teamB}"), backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Text(data.margin, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green))),
            const SizedBox(height: 20),
            if (data.innings1 != null) _buildInningsScorecard(data.teamName1, data.innings1Score, data.innings1!.overs, data.innings1!.batsmen, data.innings1!.bowlers, data.innings1!.squad, data.innings1!.extras),
            if (data.innings2 != null) _buildInningsScorecard(data.teamName2, data.innings2Score, data.innings2!.overs, data.innings2!.batsmen, data.innings2!.bowlers, data.innings2!.squad, data.innings2!.extras),
          ],
        ),
      ),
    );
  }

  Widget _buildInningsScorecard(String teamName, String score, String overs, List<Batsman> batsmen, List<Bowler> bowlers, List<Player> squad, int extras) {
    List<Player> didNotBat = squad.where((p) => !batsmen.any((b) => b.id == p.id)).toList();
    return Card(margin: const EdgeInsets.only(bottom: 16), clipBehavior: Clip.antiAlias, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), child: Column(children: [
      Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), color: const Color(0xFF00695C), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(teamName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)), Text("$score ($overs)", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))])),
      Container(color: Colors.grey.shade200, padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12), child: Row(children: const [Expanded(flex: 4, child: Text("Batter", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), Expanded(child: Text("R", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), Expanded(child: Text("B", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), Expanded(child: Text("4s", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), Expanded(child: Text("6s", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), Expanded(child: Text("SR", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))])),
      ...batsmen.map((b) => Container(decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade100))), padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12), child: Row(children: [Expanded(flex: 4, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(b.name, style: const TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.w600)), if (b.dismissal != "not out") Text(b.dismissal, style: const TextStyle(color: Colors.grey, fontSize: 11)), if (b.dismissal == "not out") const Text("not out", style: TextStyle(color: Colors.grey, fontSize: 11))])), Expanded(child: Text("${b.runs}", textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold))), Expanded(child: Text("${b.balls}", textAlign: TextAlign.center)), Expanded(child: Text("${b.fours}", textAlign: TextAlign.center)), Expanded(child: Text("${b.sixes}", textAlign: TextAlign.center)), Expanded(child: Text(b.sr, textAlign: TextAlign.center))]))).toList(),
      Container(padding: const EdgeInsets.all(12), child: Row(children: [const Text("Extras", style: TextStyle(fontWeight: FontWeight.bold)), const Spacer(), Text("$extras", style: const TextStyle(fontWeight: FontWeight.bold))])),
      Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), color: Colors.grey.shade50, child: Row(children: [const Text("Total", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), const Spacer(), Text("$score ($overs Ov)", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))])),
      if (didNotBat.isNotEmpty) Container(width: double.infinity, padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text("Did not Bat", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), const SizedBox(height: 4), Wrap(spacing: 8, children: didNotBat.map((p) => Text(p.name, style: const TextStyle(color: Color(0xFF1565C0), fontSize: 12))).toList())])),
      Container(color: Colors.grey.shade200, padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12), child: Row(children: const [Expanded(flex: 4, child: Text("Bowler", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), Expanded(child: Text("O", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), Expanded(child: Text("M", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), Expanded(child: Text("R", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), Expanded(child: Text("W", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), Expanded(child: Text("ECO", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))])),
      ...bowlers.map((b) { double economy = b.balls > 0 ? (b.runs / (b.balls/6)) : 0.0; return Container(decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade100))), padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12), child: Row(children: [Expanded(flex: 4, child: Text(b.name, style: const TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.w600))), Expanded(child: Text(b.oversDisplay, textAlign: TextAlign.center)), Expanded(child: Text("${b.maidens}", textAlign: TextAlign.center)), Expanded(child: Text("${b.runs}", textAlign: TextAlign.center)), Expanded(child: Text("${b.wickets}", textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold))), Expanded(child: Text(economy.toStringAsFixed(2), textAlign: TextAlign.center))])); }).toList(),
    ]));
  }
}

// --- STATS SCREEN ---

class TournamentStatsScreen extends StatefulWidget {
  final Tournament tournament;
  const TournamentStatsScreen({super.key, required this.tournament});

  @override
  State<TournamentStatsScreen> createState() => _TournamentStatsScreenState();
}

class _TournamentStatsScreenState extends State<TournamentStatsScreen> {
  String selectedCategory = "Most Runs";
  final List<String> battingCats = ["Most Runs", "Highest Score", "Best Average", "Best Strike Rate", "Most Hundreds", "Most Fifties", "Most Fours", "Most Sixes", "Most Nineties"];
  final List<String> bowlingCats = ["Most Wickets", "Best Bowling Average", "Best Bowling", "Most 4 Wickets", "Best Economy", "Best Bowling Strike Rate"];

  @override
  Widget build(BuildContext context) {
    List<PlayerStat> players = widget.tournament.playerStats.values.toList();
    players.sortByCategory(selectedCategory);

    bool isBattingCat = battingCats.contains(selectedCategory);

    return Row(
      children: [
        Container(width: 140, color: Colors.grey.shade100, child: ListView(children: [
          _buildHeader("Batting"), ...battingCats.map((c) => _buildNavItem(c)),
          _buildHeader("Bowling"), ...bowlingCats.map((c) => _buildNavItem(c)),
        ])),
        Expanded(
          child: Column(
            children: [
              Container(width: double.infinity, padding: const EdgeInsets.all(12), color: const Color(0xFF00695C), child: Text(selectedCategory, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: MaterialStateProperty.all(Colors.grey.shade200),
                      columnSpacing: 24,
                      columns: [
                        const DataColumn(label: Text("PLAYER", style: TextStyle(fontWeight: FontWeight.bold))),
                        const DataColumn(label: Text("MAT", style: TextStyle(fontWeight: FontWeight.bold))),
                        const DataColumn(label: Text("INNS", style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text(isBattingCat ? "RUNS" : "WKTS", style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text(isBattingCat ? "AVG" : "ECON", style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text(isBattingCat ? "SR" : "BEST", style: const TextStyle(fontWeight: FontWeight.bold))),
                        if (isBattingCat) ...[ const DataColumn(label: Text("4s")), const DataColumn(label: Text("6s")) ]
                      ],
                      rows: players.map((p) => DataRow(cells: [
                        DataCell(Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
                        DataCell(Text("${p.matches}")),
                        DataCell(Text("${p.innings}")),
                        DataCell(Text("${isBattingCat ? p.runs : p.wickets}", style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(Text(isBattingCat ? p.avg.toStringAsFixed(2) : p.econ.toStringAsFixed(2))),
                        DataCell(Text(isBattingCat ? p.sr.toStringAsFixed(1) : p.bestBowling)),
                        if (isBattingCat) ...[ DataCell(Text("${p.fours}")), DataCell(Text("${p.sixes}")) ]
                      ])).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(String title) => Padding(padding: const EdgeInsets.fromLTRB(12, 16, 8, 4), child: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade600, fontSize: 13)));
  Widget _buildNavItem(String title) {
    bool isSelected = selectedCategory == title;
    return InkWell(
      onTap: () => setState(() => selectedCategory = title),
      child: Container(
        color: isSelected ? const Color(0xFF00695C) : Colors.transparent,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        child: Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      ),
    );
  }
}

// --- Extensions for sorting and metrics ---
extension StatSorting on List<PlayerStat> {
  void sortByCategory(String category) {
    switch (category) {
      case "Most Runs": sort((a, b) => b.runs.compareTo(a.runs)); break;
      case "Highest Score": sort((a, b) => b.highestScore.compareTo(a.highestScore)); break;
      case "Best Average": sort((a, b) => b.avg.compareTo(a.avg)); break;
      case "Best Strike Rate": sort((a, b) => b.sr.compareTo(a.sr)); break;
      case "Most Hundreds": sort((a, b) => b.hundreds.compareTo(a.hundreds)); break;
      case "Most Fifties": sort((a, b) => b.fifties.compareTo(a.fifties)); break;
      case "Most Fours": sort((a, b) => b.fours.compareTo(a.fours)); break;
      case "Most Sixes": sort((a, b) => b.sixes.compareTo(a.sixes)); break;
      case "Most Nineties": sort((a, b) => b.nineties.compareTo(a.nineties)); break;
      case "Most Wickets": sort((a, b) => b.wickets.compareTo(a.wickets)); break;
      case "Best Bowling Average": sort((a, b) { if(a.wickets==0) return 1; if(b.wickets==0) return -1; return a.bowlAvg.compareTo(b.bowlAvg); }); break;
      case "Best Bowling": sort((a, b) { if (b.bbWickets != a.bbWickets) return b.bbWickets.compareTo(a.bbWickets); return a.bbRuns.compareTo(b.bbRuns); }); break;
      case "Most 4 Wickets": sort((a, b) => b.fourWickets.compareTo(a.fourWickets)); break;
      case "Best Economy": sort((a, b) { if(a.oversBowled==0) return 1; if(b.oversBowled==0) return -1; return a.econ.compareTo(b.econ); }); break;
      case "Best Bowling Strike Rate": sort((a, b) { if(a.wickets==0) return 1; if(b.wickets==0) return -1; return a.bowlSr.compareTo(b.bowlSr); }); break;
    }
  }
}

// --- Start Match Screen ---

class StartMatchScreen extends StatefulWidget {
  final String? initialTeamA;
  final String? initialTeamB;
  final Function(MatchResultData)? onMatchComplete;

  const StartMatchScreen({super.key, this.initialTeamA, this.initialTeamB, this.onMatchComplete});

  @override
  State<StartMatchScreen> createState() => _StartMatchScreenState();
}

class _StartMatchScreenState extends State<StartMatchScreen> {
  final TextEditingController _teamAController = TextEditingController(text: "India");
  final TextEditingController _teamBController = TextEditingController(text: "Australia");
  final TextEditingController _oversController = TextEditingController(text: "5");
  final TextEditingController _playersController = TextEditingController(text: "11");
  
  // Squad Lists
  List<Player> squadA = [];
  List<Player> squadB = [];
  
  // Selected Players
  Player? selectedStriker;
  Player? selectedNonStriker;
  Player? selectedBowler;

  @override
  void initState() {
    super.initState();
    if (widget.initialTeamA != null) _teamAController.text = widget.initialTeamA!;
    if (widget.initialTeamB != null) _teamBController.text = widget.initialTeamB!;
    
    // Generate default squads initially
    _generateDefaultSquads();
  }
  
  void _generateDefaultSquads() {
    int count = int.tryParse(_playersController.text) ?? 11;
    squadA = List.generate(count, (i) => Player(name: "Player ${i+1}", id: "A$i"));
    squadB = List.generate(count, (i) => Player(name: "Player ${i+1}", id: "B$i"));
    
    // Set defaults
    if(squadA.length >= 2) {
      selectedStriker = squadA[0];
      selectedNonStriker = squadA[1];
    }
    if(squadB.isNotEmpty) {
      selectedBowler = squadB[0];
    }
  }
  
  void _updateSquadSize() {
     setState(() {
        _generateDefaultSquads();
     });
  }
  
  void _showSquadEditor(List<Player> squad, String teamName) {
    showDialog(context: context, builder: (context) => StatefulBuilder(builder: (context, setStateDialog) {
       return AlertDialog(
         title: Text("Manage $teamName Squad"),
         content: SizedBox(
           width: double.maxFinite,
           child: ListView.builder(
             shrinkWrap: true,
             itemCount: squad.length,
             itemBuilder: (context, index) {
               return ListTile(
                 title: Text(squad[index].name),
                 trailing: Row(
                   mainAxisSize: MainAxisSize.min,
                   children: [
                     IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: () async {
                       TextEditingController ec = TextEditingController(text: squad[index].name);
                       await showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text("Edit Name"), content: TextField(controller: ec), actions: [TextButton(onPressed: ()=>Navigator.pop(ctx), child: const Text("OK"))]));
                       if(ec.text.isNotEmpty) setStateDialog(() => squad[index].name = ec.text);
                     }),
                     IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.red), onPressed: () {
                       setStateDialog(() => squad.removeAt(index));
                     }),
                   ],
                 ),
               );
             },
           ),
         ),
         actions: [
            TextButton(onPressed: () {
               setStateDialog(() => squad.add(Player(name: "New Player", id: "${teamName}_${DateTime.now().millisecondsSinceEpoch}")));
            }, child: const Text("ADD PLAYER")),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("DONE")),
         ],
       );
    }));
  }

  @override
  Widget build(BuildContext context) {
    bool isTournamentMode = widget.initialTeamA != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("New Match Setup"),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Team & Match Info", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: TextField(controller: _teamAController, readOnly: isTournamentMode, decoration: const InputDecoration(labelText: "Batting Team", prefixIcon: Icon(Icons.sports_cricket)))),
                const SizedBox(width: 16),
                Expanded(child: TextField(controller: _teamBController, readOnly: isTournamentMode, decoration: const InputDecoration(labelText: "Bowling Team", prefixIcon: Icon(Icons.sports_baseball)))),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: TextField(controller: _oversController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Overs", prefixIcon: Icon(Icons.timer)))),
                const SizedBox(width: 16),
                Expanded(child: TextField(controller: _playersController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Players per Team", prefixIcon: Icon(Icons.group)), onChanged: (v) => _updateSquadSize())),
              ],
            ),
            
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                 ElevatedButton(onPressed: () => _showSquadEditor(squadA, "Batting Team"), child: const Text("Manage Batting Squad")),
                 ElevatedButton(onPressed: () => _showSquadEditor(squadB, "Bowling Team"), child: const Text("Manage Bowling Squad")),
              ],
            ),

            const SizedBox(height: 32),
            const Text("Opening Players", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 16),
            
            DropdownButtonFormField<Player>(
              value: selectedStriker,
              decoration: const InputDecoration(labelText: "Striker", prefixIcon: Icon(Icons.person)),
              items: squadA.map((p) => DropdownMenuItem(value: p, child: Text(p.name))).toList(),
              onChanged: (v) => setState(() => selectedStriker = v),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Player>(
              value: selectedNonStriker,
              decoration: const InputDecoration(labelText: "Non-Striker", prefixIcon: Icon(Icons.person_outline)),
              items: squadA.map((p) => DropdownMenuItem(value: p, child: Text(p.name))).toList(),
              onChanged: (v) => setState(() => selectedNonStriker = v),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Player>(
              value: selectedBowler,
              decoration: const InputDecoration(labelText: "Opening Bowler", prefixIcon: Icon(Icons.sports)),
              items: squadB.map((p) => DropdownMenuItem(value: p, child: Text(p.name))).toList(),
              onChanged: (v) => setState(() => selectedBowler = v),
            ),

            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                if (selectedStriker == null || selectedNonStriker == null || selectedBowler == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select all openers")));
                  return;
                }
                if (selectedStriker == selectedNonStriker) {
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Striker and Non-Striker cannot be same")));
                   return;
                }

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MatchScorerScreen(
                      teamA: _teamAController.text,
                      teamB: _teamBController.text,
                      maxOvers: int.tryParse(_oversController.text) ?? 5,
                      playersPerTeam: squadA.length,
                      strikerName: selectedStriker!.name,
                      nonStrikerName: selectedNonStriker!.name,
                      bowlerName: selectedBowler!.name,
                      
                      // PASSING SQUADS
                      initialSquadA: squadA,
                      initialSquadB: squadB,
                      
                      onMatchComplete: widget.onMatchComplete,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00695C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("START MATCH"),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Screen 2: Match Scorer ---

class MatchScorerScreen extends StatefulWidget {
  final String teamA;
  final String teamB;
  final int maxOvers;
  final int playersPerTeam;
  final String strikerName;
  final String nonStrikerName;
  final String bowlerName;
  
  // New Fields
  final List<Player>? initialSquadA;
  final List<Player>? initialSquadB;
  
  final Function(MatchResultData)? onMatchComplete;

  const MatchScorerScreen({
    super.key, 
    required this.teamA, 
    required this.teamB, 
    required this.maxOvers,
    required this.playersPerTeam,
    required this.strikerName,
    required this.nonStrikerName,
    required this.bowlerName,
    this.initialSquadA,
    this.initialSquadB,
    this.onMatchComplete,
  });

  @override
  State<MatchScorerScreen> createState() => _MatchScorerScreenState();
}

class _MatchScorerScreenState extends State<MatchScorerScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  late String currentBattingTeam;
  late String currentBowlingTeam;

  // Match Stats
  int totalRuns = 0;
  int totalWickets = 0;
  int matchBalls = 0; 
  int extras = 0;
  
  late int totalPlayers;

  // Innings Data
  bool isSecondInnings = false;
  int targetScore = 0;
  InningsHistory? firstInningsData;
  
  List<String> ballHistoryDisplay = []; 
  List<BallAction> undoStack = []; 

  // Squads
  List<Player> squadBatting = [];
  List<Player> squadBowling = [];
  
  List<Batsman> activeBatsmenList = []; 
  List<Bowler> activeBowlersList = []; 
  
  late Batsman striker;
  late Batsman nonStriker;
  late Bowler currentBowler;
  String? lastBowlerId; 

  bool isMatchOver = false;
  bool isInningsBreak = false;
  String matchStatus = "";
  String? winnerTeamName;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    currentBattingTeam = widget.teamA;
    currentBowlingTeam = widget.teamB;
    totalPlayers = widget.playersPerTeam;

    // Init Squads from passed args or generate defaults
    if (widget.initialSquadA != null && widget.initialSquadB != null) {
       squadBatting = List.from(widget.initialSquadA!);
       squadBowling = List.from(widget.initialSquadB!);
    } else {
       _initSquads();
    }

    // Ensure names match passed args
    // Find players in squad matching names or just create new objects linked to them
    Player? sP = squadBatting.firstWhere((p) => p.name == widget.strikerName, orElse: () => Player(name: widget.strikerName, id: "s_init"));
    Player? nsP = squadBatting.firstWhere((p) => p.name == widget.nonStrikerName, orElse: () => Player(name: widget.nonStrikerName, id: "ns_init"));
    Player? bP = squadBowling.firstWhere((p) => p.name == widget.bowlerName, orElse: () => Player(name: widget.bowlerName, id: "b_init"));

    striker = Batsman(name: sP.name, id: sP.id);
    nonStriker = Batsman(name: nsP.name, id: nsP.id);
    currentBowler = Bowler(name: bP.name, id: bP.id);

    activeBatsmenList.add(striker);
    activeBatsmenList.add(nonStriker);
    activeBowlersList.add(currentBowler);
  }

  void _initSquads() {
    squadBatting = List.generate(totalPlayers, (index) => Player(name: "Player ${index + 1}", id: "bat_$index"));
    squadBowling = List.generate(totalPlayers, (index) => Player(name: "Player ${index + 1}", id: "bowl_$index"));
  }

  void _addNewPlayerToSquads() {
    setState(() {
      totalPlayers++;
      squadBatting.add(Player(name: "Player $totalPlayers", id: "bat_${totalPlayers-1}"));
      squadBowling.add(Player(name: "Player $totalPlayers", id: "bowl_${totalPlayers-1}"));
    });
  }

  void _finishMatchAndSave() async {
    if (widget.onMatchComplete != null) {
      // Show Save Message First
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(children: [Icon(Icons.check_circle, color: Colors.white), SizedBox(width: 10), Text("Match Saved Successfully!")]),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 1),
        )
      );

      // Wait briefly
      await Future.delayed(const Duration(seconds: 1));

      String winner = winnerTeamName ?? "Tie";
      String margin = matchStatus;

      List<Batsman> allBats = [];
      List<Bowler> allBowls = [];
      
      if (firstInningsData != null) {
        allBats.addAll(firstInningsData!.batsmen);
        allBowls.addAll(firstInningsData!.bowlers);
      }
      allBats.addAll(activeBatsmenList);
      allBowls.addAll(activeBowlersList);

      // Need to correctly assign innings to match data
      // We need full InningHistory object for innings2 as well for the detail screen
      InningsHistory innings2Data = InningsHistory(
        teamName: currentBattingTeam,
        totalRuns: totalRuns,
        totalWickets: totalWickets,
        overs: "${matchBalls ~/ 6}.${matchBalls % 6}",
        batsmen: List.from(activeBatsmenList),
        bowlers: List.from(activeBowlersList),
        squad: squadBatting,
        extras: extras,
      );

      MatchResultData result = MatchResultData(
        winner: winner,
        margin: margin,
        allBatsmen: allBats,
        allBowlers: allBowls,
        innings1: firstInningsData,
        innings2: innings2Data,
        teamName1: firstInningsData?.teamName ?? "",
        teamName2: currentBattingTeam,
        innings1Score: firstInningsData != null ? "${firstInningsData!.totalRuns}/${firstInningsData!.totalWickets}" : "",
        innings2Score: "$totalRuns/$totalWickets", fullSquad: [],
      );

      // Pop first, then call callback to update parent state to avoid context issues
      if (mounted) Navigator.pop(context);
      widget.onMatchComplete!(result);
    } else {
      Navigator.pop(context);
    }
  }

  void _showSquadManagementDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Manage Squads"),
            content: SizedBox(
              width: double.maxFinite,
              height: 450,
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    Text("Total Players: $totalPlayers", style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    TabBar(
                      labelColor: Theme.of(context).primaryColor,
                      unselectedLabelColor: Colors.grey,
                      tabs: const [ Tab(text: "Batting Team"), Tab(text: "Bowling Team") ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildSquadList(squadBatting, setStateDialog),
                          _buildSquadList(squadBowling, setStateDialog),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: () {
                        _addNewPlayerToSquads();
                        setStateDialog(() {}); 
                      }, 
                      icon: const Icon(Icons.add),
                      label: const Text("Add New Player"),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            actions: [ TextButton(onPressed: () => Navigator.pop(context), child: const Text("CLOSE")) ],
          );
        }
      ),
    );
  }

  Widget _buildSquadList(List<Player> squad, StateSetter setStateDialog) {
    return ListView.builder(
      itemCount: squad.length,
      itemBuilder: (context, index) {
        final player = squad[index];
        return ListTile(
          dense: true,
          title: Text("${index + 1}. ${player.name}"),
          trailing: IconButton(
            icon: const Icon(Icons.edit, size: 18),
            onPressed: () async {
              await _editPlayerNameDialog(player);
              setStateDialog(() {}); 
            },
          ),
        );
      },
    );
  }

  Future<void> _editPlayerNameDialog(Player player) async {
    TextEditingController controller = TextEditingController(text: player.name);
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Player Name"),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          ElevatedButton(onPressed: () {
            if (controller.text.isNotEmpty) {
              setState(() {
                player.name = controller.text;
                _updateActivePlayerName(player.id, controller.text);
              });
            }
            Navigator.pop(context);
          }, child: const Text("SAVE")),
        ],
      ),
    );
  }

  void _updateActivePlayerName(String id, String newName) {
    for (var b in activeBatsmenList) { if (b.id == id) b.name = newName; }
    if (striker.id == id) striker.name = newName;
    if (nonStriker.id == id) nonStriker.name = newName;
    for (var b in activeBowlersList) { if (b.id == id) b.name = newName; }
    if (currentBowler.id == id) currentBowler.name = newName;
  }

  // --- SCORING LOGIC HANDLERS ---
  
  Future<void> _processDelivery({
    required int runsByBat, required int extraRuns, bool isWide = false, bool isNoBall = false, 
    bool isWicket = false, String? wicketType, String? fielderName, bool isStrikerOut = true, 
  }) async {
    if (isMatchOver || isInningsBreak) return;

    setState(() {
      BallAction action = BallAction(
        runs: runsByBat, extras: extraRuns, isWide: isWide, isNoBall: isNoBall, isWicket: isWicket, swapped: false, overChanged: false,
        strikerSnapshot: striker.clone(), nonStrikerSnapshot: nonStriker.clone(), bowlerSnapshot: currentBowler.clone(),
        totalRunsSnapshot: totalRuns, totalWicketsSnapshot: totalWickets, matchBallsSnapshot: matchBalls, extrasSnapshot: extras,
        historyItemSnapshot: "", dismissedBatsman: isWicket ? (isStrikerOut ? striker : nonStriker) : null, lastBowlerIdSnapshot: lastBowlerId,
      );

      int totalDeliveryRuns = runsByBat + extraRuns;
      totalRuns += totalDeliveryRuns;
      if (isWide || isNoBall) extras += extraRuns;

      bool isLegal = !isWide && !isNoBall;
      if (isLegal) { matchBalls++; currentBowler.balls++; }

      currentBowler.runs += totalDeliveryRuns;

      if (!isWide) {
        striker.balls++; striker.runs += runsByBat;
        if (runsByBat == 4) striker.fours++;
        if (runsByBat == 6) striker.sixes++;
      }

      if (isWicket) {
        if (wicketType != "Retired Hurt") totalWickets++;
        Batsman victim = isStrikerOut ? striker : nonStriker;
        String dismissalText = "out";
        if (wicketType == "Bowled") dismissalText = "b ${currentBowler.name}";
        else if (wicketType == "Catch") dismissalText = "c $fielderName b ${currentBowler.name}";
        else if (wicketType == "Run Out") dismissalText = "run out ($fielderName)";
        else if (wicketType == "Obstructing the Field") dismissalText = "obstructing the field";
        else if (wicketType == "Retired Hurt") dismissalText = "retired hurt";
        else dismissalText = "b ${currentBowler.name}";

        victim.dismissal = dismissalText;
        bool bowlerCredit = isLegal && (wicketType == "Bowled" || wicketType == "Catch" || wicketType == "LBW" || wicketType == "Stumped" || wicketType == "Hit Wicket");
        if (bowlerCredit) currentBowler.wickets++;
      }

      String prefix = isLegal ? "${(matchBalls~/6)}.${matchBalls%6}" : "Ex";
      String label = isWicket ? "W " : (isWide ? "${1 + runsByBat}WD " : (isNoBall ? "${1 + runsByBat}NB " : "$runsByBat "));
      String historyText = "$prefix - $label";
      ballHistoryDisplay.insert(0, historyText);
      
      undoStack.add(BallAction(
        runs: action.runs, extras: action.extras, isWide: action.isWide, isNoBall: action.isNoBall, isWicket: action.isWicket, swapped: action.swapped, overChanged: action.overChanged,
        strikerSnapshot: action.strikerSnapshot, nonStrikerSnapshot: nonStriker.clone(), bowlerSnapshot: action.bowlerSnapshot,
        totalRunsSnapshot: action.totalRunsSnapshot, totalWicketsSnapshot: action.totalWicketsSnapshot, matchBallsSnapshot: action.matchBallsSnapshot, extrasSnapshot: action.extrasSnapshot,
        historyItemSnapshot: historyText, dismissedBatsman: action.dismissedBatsman, lastBowlerIdSnapshot: action.lastBowlerIdSnapshot,
      ));

      bool swap = (runsByBat % 2 != 0);
      bool isOverEnd = (matchBalls > 0 && matchBalls % 6 == 0 && isLegal);

      if (isOverEnd) {
        swap = !swap;
        ballHistoryDisplay.insert(0, "End of Over ${matchBalls~/6}");
        undoStack.last = _updateAction(undoStack.last, overChanged: true);
        lastBowlerId = currentBowler.id;
      }

      if (swap) {
        _swapBatsmen();
        undoStack.last = _updateAction(undoStack.last, swapped: true);
      }

      _checkMatchStatus();
    });

    if (isMatchOver || isInningsBreak) return;
    if (isWicket && activeBatsmenList.length < totalPlayers) await _showNewBatsmanDialog(isStrikerOut);
    if (matchBalls > 0 && matchBalls % 6 == 0 && !isWide && !isNoBall && (matchBalls ~/ 6) < widget.maxOvers) await _showNewBowlerDialog();
  }

  void _handleRun(int runs) => _processDelivery(runsByBat: runs, extraRuns: 0);
  
  void _handleWide() {
    showModalBottomSheet(context: context, builder: (context) => Container(padding: const EdgeInsets.all(16), child: Wrap(spacing: 12, children: [
      _actionChip("Wide (1)", () => _processDelivery(runsByBat: 0, extraRuns: 1, isWide: true)),
      _actionChip("WD + 1", () => _processDelivery(runsByBat: 1, extraRuns: 1, isWide: true)),
      _actionChip("WD + 2", () => _processDelivery(runsByBat: 2, extraRuns: 1, isWide: true)),
      _actionChip("WD + 3", () => _processDelivery(runsByBat: 3, extraRuns: 1, isWide: true)),
      _actionChip("WD + 4", () => _processDelivery(runsByBat: 4, extraRuns: 1, isWide: true)),
    ])));
  }

  void _handleNoBall() {
    showModalBottomSheet(context: context, builder: (context) => Container(padding: const EdgeInsets.all(16), child: Wrap(spacing: 12, children: [
      _actionChip("NB (1)", () => _processDelivery(runsByBat: 0, extraRuns: 1, isNoBall: true)),
      _actionChip("NB + 1", () => _processDelivery(runsByBat: 1, extraRuns: 1, isNoBall: true)),
      _actionChip("NB + 2", () => _processDelivery(runsByBat: 2, extraRuns: 1, isNoBall: true)),
      _actionChip("NB + 3", () => _processDelivery(runsByBat: 3, extraRuns: 1, isNoBall: true)),
      _actionChip("NB + 4", () => _processDelivery(runsByBat: 4, extraRuns: 1, isNoBall: true)),
      _actionChip("NB + 6", () => _processDelivery(runsByBat: 6, extraRuns: 1, isNoBall: true)),
    ])));
  }

  void _handleWicket() {
    String selectedType = "Catch";
    TextEditingController fielderCtrl = TextEditingController();
    bool isStrikerOut = true;
    showDialog(context: context, builder: (context) => StatefulBuilder(builder: (context, set) => AlertDialog(
      title: const Text("Wicket"),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        DropdownButton<String>(value: selectedType, isExpanded: true, items: ["Catch", "Bowled", "Run Out", "LBW", "Stumped", "Hit Wicket", "Obstructing the Field", "Retired Hurt"].map((e)=>DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v)=>set(()=>selectedType=v!)),
        if (selectedType == "Catch" || selectedType == "Run Out" || selectedType == "Stumped" || selectedType == "Obstructing the Field") 
          TextField(controller: fielderCtrl, decoration: const InputDecoration(labelText: "Fielder / Reason")),
        Row(children: [
          Expanded(child: RadioListTile(title: Text(striker.name), value: true, groupValue: isStrikerOut, onChanged: (v)=>set(()=>isStrikerOut=true))),
          Expanded(child: RadioListTile(title: Text(nonStriker.name), value: false, groupValue: isStrikerOut, onChanged: (v)=>set(()=>isStrikerOut=false))),
        ])
      ]),
      actions: [
        ElevatedButton(onPressed: (){ Navigator.pop(context); _processDelivery(runsByBat: 0, extraRuns: 0, isWicket: true, wicketType: selectedType, fielderName: fielderCtrl.text, isStrikerOut: isStrikerOut); }, child: const Text("OUT"))
      ],
    )));
  }

  BallAction _updateAction(BallAction action, {bool? swapped, bool? overChanged}) {
    return BallAction(runs: action.runs, extras: action.extras, isWide: action.isWide, isNoBall: action.isNoBall, isWicket: action.isWicket, swapped: swapped ?? action.swapped, overChanged: overChanged ?? action.overChanged, strikerSnapshot: action.strikerSnapshot, nonStrikerSnapshot: action.nonStrikerSnapshot, bowlerSnapshot: action.bowlerSnapshot, totalRunsSnapshot: action.totalRunsSnapshot, totalWicketsSnapshot: action.totalWicketsSnapshot, matchBallsSnapshot: action.matchBallsSnapshot, extrasSnapshot: action.extrasSnapshot, historyItemSnapshot: action.historyItemSnapshot, dismissedBatsman: action.dismissedBatsman, lastBowlerIdSnapshot: action.lastBowlerIdSnapshot);
  }

  void _undoLastBall() {
    if (undoStack.isEmpty) return;
    setState(() {
      BallAction last = undoStack.removeLast();
      totalRuns = last.totalRunsSnapshot; totalWickets = last.totalWicketsSnapshot; matchBalls = last.matchBallsSnapshot; extras = last.extrasSnapshot; lastBowlerId = last.lastBowlerIdSnapshot;
      if (ballHistoryDisplay.isNotEmpty && last.historyItemSnapshot.isNotEmpty) ballHistoryDisplay.removeAt(0);
      if (last.overChanged && ballHistoryDisplay.isNotEmpty && ballHistoryDisplay.first.startsWith("End")) ballHistoryDisplay.removeAt(0);
      _restoreBatsmanState(striker, last.strikerSnapshot); _restoreBatsmanState(nonStriker, last.nonStrikerSnapshot); _restoreBowlerState(currentBowler, last.bowlerSnapshot);
      _updateActivePlayerName(striker.id, striker.name); _updateActivePlayerName(nonStriker.id, nonStriker.name);
      isMatchOver = false; isInningsBreak = false; matchStatus = "";
    });
  }

  void _restoreBatsmanState(Batsman t, Batsman s) { t.runs = s.runs; t.balls = s.balls; t.fours = s.fours; t.sixes = s.sixes; t.dismissal = s.dismissal; }
  void _restoreBowlerState(Bowler t, Bowler s) { t.runs = s.runs; t.wickets = s.wickets; t.balls = s.balls; t.maidens = s.maidens; }

  void _checkMatchStatus() {
    int wicketLimit = totalPlayers - 1;
    if (isSecondInnings) {
      if (totalRuns >= targetScore) {
        setState(() { 
          isMatchOver = true; 
          winnerTeamName = currentBattingTeam; // Set explicitly
          matchStatus = "$currentBattingTeam Won by ${wicketLimit - totalWickets + 1} Wickets!"; 
        });
      } else if (totalWickets >= wicketLimit || matchBalls ~/ 6 >= widget.maxOvers) {
        setState(() { 
          isMatchOver = true; 
          if (totalRuns == targetScore - 1) {
             matchStatus = "Match Tied!";
             winnerTeamName = "Tie";
          } else {
             winnerTeamName = currentBowlingTeam; // Set explicitly
             matchStatus = "$currentBowlingTeam Won by ${targetScore - totalRuns - 1} Runs!";
          }
        });
      }
    } else {
      if (totalWickets >= wicketLimit || matchBalls ~/ 6 >= widget.maxOvers) {
        setState(() { isInningsBreak = true; targetScore = totalRuns + 1; matchStatus = "End of 1st Innings. Target: $targetScore"; });
      }
    }
  }

  void _swapBatsmen() { Batsman temp = striker; striker = nonStriker; nonStriker = temp; }

  Future<void> _showNewBatsmanDialog(bool isStrikerOut) async {
    List<Player> available = squadBatting.where((p) => p.id != striker.id && p.id != nonStriker.id && !activeBatsmenList.any((b) => b.id == p.id && b.dismissal != "not out")).toList();
    Player? selected = available.isNotEmpty ? available.first : null;
    TextEditingController nameCtrl = TextEditingController(text: selected?.name ?? "");

    await showDialog(context: context, barrierDismissible: false, builder: (context) => AlertDialog(
      title: const Text("Next Bat"), 
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        DropdownButton<Player>(
          value: selected, 
          isExpanded: true,
          hint: const Text("Select Player"),
          items: available.map((e)=>DropdownMenuItem(value: e, child: Text(e.name))).toList(), 
          onChanged: (v) { 
            nameCtrl.text = v!.name; 
            (context as Element).markNeedsBuild();
            selected = v;
          }
        ),
        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Edit Name"), autofocus: true), 
      ]),
      actions: [
        ElevatedButton(onPressed: (){ 
          if (selected == null) return;
          setState((){ 
            Batsman newB = Batsman(name: nameCtrl.text, id: selected!.id); 
            activeBatsmenList.add(newB); 
            if(isStrikerOut) striker=newB; else nonStriker=newB; 
          }); 
          Navigator.pop(context); 
        }, child: const Text("CONFIRM"))
      ]
    ));
  }

  Future<void> _showNewBowlerDialog() async {
    List<Player> available = squadBowling.where((p) => p.id != lastBowlerId).toList();
    Player? selected = available.isNotEmpty ? available.first : null;
    TextEditingController nameCtrl = TextEditingController(text: selected?.name ?? "");

    await showDialog(context: context, barrierDismissible: false, builder: (context) => AlertDialog(
      title: const Text("Next Bowler"), 
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        DropdownButton<Player>(
          value: selected, 
          isExpanded: true,
          hint: const Text("Select Bowler"),
          items: available.map((e)=>DropdownMenuItem(value: e, child: Text(e.name))).toList(), 
          onChanged: (v) {
             nameCtrl.text = v!.name;
             (context as Element).markNeedsBuild();
             selected = v;
          }
        ),
        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Edit Name"), autofocus: true), 
      ]),
      actions: [
        ElevatedButton(onPressed: (){ 
          if (selected == null) return;
          setState((){ 
            var existing = activeBowlersList.where((b) => b.id == selected!.id);
            if (existing.isNotEmpty) {
              currentBowler = existing.first;
              currentBowler.name = nameCtrl.text; 
            } else {
              currentBowler = Bowler(name: nameCtrl.text, id: selected!.id);
              activeBowlersList.add(currentBowler);
            }
          }); 
          Navigator.pop(context); 
        }, child: const Text("CONFIRM"))
      ]
    ));
  }

  Future<void> _startSecondInningsDialog() async {
    List<Player> openers = squadBowling; List<Player> bowlers = squadBatting;
    Player? s = openers[0], ns = openers.length>1?openers[1]:openers[0], b = bowlers[0];
    
    TextEditingController sCtrl = TextEditingController(text: s.name);
    TextEditingController nsCtrl = TextEditingController(text: ns.name);
    TextEditingController bCtrl = TextEditingController(text: b.name);

    await showDialog(context: context, barrierDismissible: false, builder: (context) => StatefulBuilder(builder: (context, set) => AlertDialog(
      title: const Text("Start 2nd Innings"),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text("Target: $targetScore"),
          DropdownButton<Player>(value: s, items: openers.map((e)=>DropdownMenuItem(value: e, child: Text(e.name))).toList(), onChanged: (v)=>{ set(()=>s=v), sCtrl.text=v!.name }),
          TextField(controller: sCtrl, decoration: const InputDecoration(labelText: "Striker Name")),
          DropdownButton<Player>(value: ns, items: openers.map((e)=>DropdownMenuItem(value: e, child: Text(e.name))).toList(), onChanged: (v)=>{ set(()=>ns=v), nsCtrl.text=v!.name }),
          TextField(controller: nsCtrl, decoration: const InputDecoration(labelText: "Non-Striker Name")),
          DropdownButton<Player>(value: b, items: bowlers.map((e)=>DropdownMenuItem(value: e, child: Text(e.name))).toList(), onChanged: (v)=>{ set(()=>b=v), bCtrl.text=v!.name }),
          TextField(controller: bCtrl, decoration: const InputDecoration(labelText: "Bowler Name")),
        ]),
      ),
      actions: [ElevatedButton(onPressed: (){
        if(s!.id == ns!.id) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Striker and Non-Striker cannot be same!"))); return; }
        
        setState((){
          firstInningsData = InningsHistory(teamName: currentBattingTeam, totalRuns: totalRuns, totalWickets: totalWickets, overs: "${matchBalls ~/ 6}.${matchBalls % 6}", batsmen: List.from(activeBatsmenList), bowlers: List.from(activeBowlersList), squad: squadBatting, extras: extras);
          String t = currentBattingTeam; currentBattingTeam = currentBowlingTeam; currentBowlingTeam = t;
          List<Player> sq = squadBatting; squadBatting = squadBowling; squadBowling = sq;
          totalRuns=0; totalWickets=0; matchBalls=0; extras=0; ballHistoryDisplay.clear(); undoStack.clear(); activeBatsmenList.clear(); activeBowlersList.clear(); lastBowlerId=null;
          
          striker=Batsman(name: sCtrl.text, id: s!.id); 
          nonStriker=Batsman(name: nsCtrl.text, id: ns!.id); 
          currentBowler=Bowler(name: bCtrl.text, id: b!.id);
          
          activeBatsmenList=[striker, nonStriker]; activeBowlersList=[currentBowler];
          isSecondInnings=true; isInningsBreak=false; matchStatus="";
        }); Navigator.pop(context);
      }, child: const Text("START"))],
    )));
  }

  Widget _actionChip(String l, VoidCallback t) => ActionChip(label: Text(l), onPressed: (){ Navigator.pop(context); t(); });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("$currentBattingTeam vs $currentBowlingTeam"), backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white, actions: [IconButton(icon: const Icon(Icons.more_vert), onPressed: _showSquadManagementDialog)], bottom: TabBar(controller: _tabController, indicatorColor: Colors.white, labelColor: Colors.white, unselectedLabelColor: Colors.white70, tabs: const [Tab(text: "SCORING"), Tab(text: "SCORECARD"), Tab(text: "COMMENTARY")])),
      body: TabBarView(controller: _tabController, children: [_buildScoringTab(), _buildScorecardTab(), _buildCommentaryTab()]),
    );
  }

  Widget _buildScoringTab() {
    return Column(
      children: [
        if (isMatchOver || isInningsBreak)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: isInningsBreak ? Colors.orangeAccent : Colors.redAccent,
            child: Column(
              children: [
                Text(
                  matchStatus,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                if (isInningsBreak)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: ElevatedButton(
                      onPressed: _startSecondInningsDialog,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                      child: const Text("Start 2nd Innings"),
                    ),
                  )
                else if (isMatchOver)
                   ElevatedButton.icon(
                      onPressed: _finishMatchAndSave,
                      icon: const Icon(Icons.save),
                      label: const Text("End & Save Match"),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                   )
              ],
            ),
          ),

        Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFE0F2F1),
            border: Border(bottom: BorderSide(color: Colors.teal.shade200)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(currentBattingTeam, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF004D40)), overflow: TextOverflow.ellipsis),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text("$totalRuns", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Color(0xFF00695C))),
                      Text("/$totalWickets", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF00695C))),
                    ],
                  ),
                  if (isSecondInnings)
                    Text("Target: $targetScore", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.teal)),
                    child: Text("Overs: ${matchBalls~/6}.${matchBalls%6} / ${widget.maxOvers}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
                  ),
                  const SizedBox(height: 4),
                  Text("CRR: ${(totalRuns / (matchBalls == 0 ? 1 : matchBalls/6)).toStringAsFixed(2)}", style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  if (isSecondInnings)
                     Text("Need ${targetScore - totalRuns} off ${(widget.maxOvers * 6) - matchBalls}", style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ),

        Expanded(
          child: Container(
            color: Colors.grey[50],
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  _buildActiveBatsman(striker, true, (newName, newId) {
                    setState(() {
                      if (newId != null && newId != striker.id) striker.id = newId;
                      striker.name = newName;
                      _updateActivePlayerName(striker.id, newName);
                    });
                  }),
                  const SizedBox(height: 8),
                  _buildActiveBatsman(nonStriker, false, (newName, newId) {
                    setState(() {
                      if (newId != null && newId != nonStriker.id) nonStriker.id = newId;
                      nonStriker.name = newName;
                      _updateActivePlayerName(nonStriker.id, newName);
                    });
                  }),
                  const SizedBox(height: 16),
                  
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white, 
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(currentBowler.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const Text("Bowling", style: TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, size: 16, color: Colors.grey),
                              onPressed: () async {
                                await _editPlayerNameDialog(Player(name: currentBowler.name, id: currentBowler.id));
                                setState(() {});
                              },
                            )
                          ],
                        ),
                        Row(
                          children: [
                             _statItem("O", currentBowler.oversDisplay),
                             _statItem("M", "${currentBowler.maidens}"),
                             _statItem("R", "${currentBowler.runs}"),
                             _statItem("W", "${currentBowler.wickets}"),
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        _buildControlPad(),
      ],
    );
  }

  Widget _buildControlPad() {
    return Container(padding: const EdgeInsets.all(12), color: Colors.white, child: Column(children: [
      Row(children: [_scoreBtn("0", ()=>_handleRun(0)), _scoreBtn("1", ()=>_handleRun(1)), _scoreBtn("2", ()=>_handleRun(2)), _scoreBtn("3", ()=>_handleRun(3))]),
      const SizedBox(height: 8),
      Row(children: [_scoreBtn("4", ()=>_handleRun(4), color: Colors.green), _scoreBtn("6", ()=>_handleRun(6), color: Colors.green), _scoreBtn("WD", _handleWide, color: Colors.orange), _scoreBtn("NB", _handleNoBall, color: Colors.orange)]),
      const SizedBox(height: 8),
      Row(children: [_scoreBtn("OUT", _handleWicket, color: Colors.red, flex: 2), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: _undoLastBall, style: ElevatedButton.styleFrom(backgroundColor: Colors.grey, padding: const EdgeInsets.symmetric(vertical: 20)), child: const Icon(Icons.undo, color: Colors.white)))])
    ]));
  }

  Widget _scoreBtn(String l, VoidCallback t, {Color? color, int flex=1}) => Expanded(flex: flex, child: Container(margin: const EdgeInsets.symmetric(horizontal: 2), child: ElevatedButton(onPressed: t, style: ElevatedButton.styleFrom(backgroundColor: color ?? Colors.white, foregroundColor: color != null ? Colors.white : Colors.black, padding: const EdgeInsets.symmetric(vertical: 20)), child: Text(l, style: const TextStyle(fontWeight: FontWeight.bold)))));
  
  Widget _buildScorecardTab() => SingleChildScrollView(child: Column(children: [
    if (firstInningsData != null) _buildFullInningsTable(firstInningsData!.teamName, "${firstInningsData!.totalRuns}/${firstInningsData!.totalWickets}", firstInningsData!.batsmen, firstInningsData!.bowlers, firstInningsData!.squad),
    _buildFullInningsTable(currentBattingTeam, "$totalRuns/$totalWickets", activeBatsmenList, activeBowlersList, squadBatting)
  ]));

  Widget _buildFullInningsTable(String team, String score, List<Batsman> bats, List<Bowler> bowls, List<Player> fullSquad) {
    List<Player> didNotBat = fullSquad.where((p) => !bats.any((b) => b.id == p.id)).toList();

    return Card(margin: const EdgeInsets.all(8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.all(8.0), child: Text("$team - $score", style: const TextStyle(fontWeight: FontWeight.bold))),
      const Divider(),
      ...bats.map((b) => ListTile(title: Text(b.name), subtitle: Text(b.dismissal), trailing: Text("${b.runs}(${b.balls})"))),
      if (didNotBat.isNotEmpty) ...[
        const Divider(),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: Text("Yet to Bat", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(spacing: 8, children: didNotBat.map((p) => Chip(label: Text(p.name, style: const TextStyle(fontSize: 10)))).toList()),
        )
      ],
      const Divider(),
      const Padding(padding: EdgeInsets.all(8.0), child: Text("Bowling", style: TextStyle(fontWeight: FontWeight.bold))),
      ...bowls.map((b) => ListTile(title: Text(b.name), trailing: Text("${b.wickets}/${b.runs} (${b.oversDisplay})")))
    ]));
  }

  Widget _buildCommentaryTab() {
    return ListView.builder(
      itemCount: ballHistoryDisplay.length,
      itemBuilder: (context, index) {
        final text = ballHistoryDisplay[index];
        bool isOverEnd = text.startsWith("End");
        bool isWicket = text.contains("W") && !text.contains("WD");
        
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: isOverEnd ? Colors.blueGrey.shade50 : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isWicket ? Colors.red : Colors.grey.shade200,
              radius: 14,
              child: isOverEnd 
                ? const Icon(Icons.timer, size: 14, color: Colors.black54)
                : Text(text.split("-").last.trim().replaceAll(RegExp(r'[^0-9A-Z]'), ''), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isWicket ? Colors.white : Colors.black)),
            ),
            title: Text(text, style: TextStyle(fontWeight: isOverEnd ? FontWeight.bold : FontWeight.w500, fontSize: 14)),
          ),
        );
      },
    );
  }

  Widget _buildActiveBatsman(Batsman b, bool isOnStrike, Function(String, String?) onEdit) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isOnStrike ? Colors.white : Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: isOnStrike ? Border.all(color: const Color(0xFF00695C), width: 1.5) : Border.all(color: Colors.transparent),
        boxShadow: isOnStrike ? [BoxShadow(color: Colors.teal.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))] : [],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.person, color: isOnStrike ? const Color(0xFF00695C) : Colors.grey),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(b.name, style: TextStyle(fontSize: 16, fontWeight: isOnStrike ? FontWeight.bold : FontWeight.w500)),
                      if(isOnStrike) const Padding(
                        padding: EdgeInsets.only(left: 4.0),
                        child: Icon(Icons.star, size: 12, color: Colors.orange),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, size: 16, color: Colors.grey),
                        onPressed: () async {
                          await _editPlayerNameDialog(Player(name: b.name, id: b.id));
                          onEdit(b.name, null); 
                        },
                      )
                    ],
                  ),
                  Text("SR: ${b.sr}", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ],
          ),
          Text("${b.runs}(${b.balls})", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }
  
  Widget _statItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}