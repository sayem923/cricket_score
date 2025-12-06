import 'package:flutter/material.dart';
import '../../models/models.dart';
import 'match_scorer_screen.dart';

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