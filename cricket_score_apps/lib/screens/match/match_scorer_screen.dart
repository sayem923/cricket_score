import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../utils/extensions.dart';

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