import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

import '/providers/coin_provider.dart';
import '/ui/shared/appbar.dart';

/// Weekly + lifetime earners leaderboard (segmented tabs).
class CoinLeaderboardScreen extends StatefulWidget {
  @override
  CoinLeaderboardScreenState createState() => CoinLeaderboardScreenState();
}

class CoinLeaderboardScreenState extends State<CoinLeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CoinProvider>(context, listen: false).fetchLeaderboard();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  String _medal(int rank) {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '#$rank';
    }
  }

  Widget _board(List<dynamic> rows) {
    if (rows.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.only(top: 48),
          child: Text("No earners yet — be the first! 🚀"),
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: rows.length,
      itemBuilder: (context, i) {
        final row = rows[i] is Map ? rows[i] : {};
        final rank = row['rank'] ?? i + 1;
        return Card(
          margin: EdgeInsets.only(bottom: 8),
          shape: rank == 1
              ? RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: Color(0xFFF5C542), width: 1.5),
                )
              : RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ListTile(
            leading: Text(_medal((rank as num).toInt()),
                style: TextStyle(fontSize: rank <= 3 ? 24 : 16, fontWeight: FontWeight.bold)),
            title: Text("${row['name'] ?? '—'}"),
            trailing: Text("🪙 ${row['total'] ?? 0}",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber)),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Provider.of<CoinProvider>(context);
    final lb = p.leaderboard;
    final mine = lb != null && lb['mine'] is Map ? lb['mine'] : {};
    final myWeekRank = mine['week_rank'];

    return Scaffold(
      appBar: AppBar(
        title: Text("Top earners".tr()),
        centerTitle: true,
        backgroundColor: Theme.of(context).primaryColorDark,
      ),
      body: Column(
        children: [
          if (myWeekRank != null)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              color: Colors.amber.withOpacity(0.12),
              child: Text(
                "You are #$myWeekRank this week • ${mine['week_total'] ?? 0} coins",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          TabBar(
            controller: _tabs,
            labelColor: Colors.amber,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFFF5C542),
            tabs: [
              Tab(text: "This week".tr()),
              Tab(text: "All time".tr()),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _board(lb != null && lb['week'] is List ? lb['week'] as List : []),
                _board(lb != null && lb['lifetime'] is List ? lb['lifetime'] as List : []),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
