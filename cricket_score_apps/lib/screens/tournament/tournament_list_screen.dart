import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../utils/globals.dart';
import 'tournament_dashboard.dart';

class TournamentListScreen extends StatefulWidget {
  const TournamentListScreen({super.key});

  @override
  State<TournamentListScreen> createState() => _TournamentListScreenState();
}

class _TournamentListScreenState extends State<TournamentListScreen> {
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