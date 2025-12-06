import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../utils/extensions.dart';
import '../match/match_detail_screen.dart';
import '../match/start_match_screen.dart';
import 'tournament_stats_screen.dart';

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