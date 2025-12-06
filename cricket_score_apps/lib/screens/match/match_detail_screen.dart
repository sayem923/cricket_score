import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../utils/extensions.dart';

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