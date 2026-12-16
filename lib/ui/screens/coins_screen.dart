import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

import '/common/global.dart';
import '/providers/coin_provider.dart';
import '/ui/shared/appbar.dart';
import 'coin_tasks_screen.dart';
import 'coin_leaderboard_screen.dart';

/// Coins home: balance hero, daily check-in, earn entry, offerwalls,
/// VIP passes, leaderboard preview, history. Matches the website /coins
/// centre so both stay in sync.
class CoinsScreen extends StatefulWidget {
  @override
  CoinsScreenState createState() => CoinsScreenState();
}

class CoinsScreenState extends State<CoinsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = Provider.of<CoinProvider>(context, listen: false);
      p.fetchBalance();
      p.fetchTasks();
      p.fetchLeaderboard();
    });
  }

  void _toast(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black87,
      textColor: Colors.white,
    );
  }

  Future<void> _claimCheckin(CoinProvider p) async {
    final res = await p.claimTask('daily_checkin');
    if (res['success'] == true) {
      _toast('+${res['earned']} coins! 🔥 ${res['streak'] ?? ''}');
      p.fetchTasks();
    } else {
      _toast(res['message']?.toString() ?? 'Could not check in.');
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = Provider.of<CoinProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Coins".tr()),
        centerTitle: true,
        backgroundColor: Theme.of(context).primaryColorDark,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await p.fetchBalance();
          await p.fetchTasks();
          await p.fetchLeaderboard();
        },
        child: p.loading && p.coins == 0
            ? Center(child: CircularProgressIndicator())
            : ListView(
                padding: EdgeInsets.all(16),
                children: [
                  _balanceHero(context, p),
                  SizedBox(height: 16),
                  _checkinCard(context, p),
                  SizedBox(height: 16),
                  _earnEntry(context, p),
                  SizedBox(height: 16),
                  _walls(context, p),
                  SizedBox(height: 16),
                  _vipPlans(context, p),
                  SizedBox(height: 16),
                  _leaderboardPreview(context, p),
                  SizedBox(height: 16),
                  _history(context, p),
                ],
              ),
      ),
    );
  }

  Widget _balanceHero(BuildContext context, CoinProvider p) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0B1220), Color(0xFF12263A), Color(0xFF0E3A4D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("YOUR BALANCE".tr(),
              style: TextStyle(color: Colors.amber, fontSize: 11, letterSpacing: 1.2)),
          SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("🪙", style: TextStyle(fontSize: 30)),
              SizedBox(width: 8),
              Text("${p.coins}",
                  style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
              SizedBox(width: 6),
              Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text("coins".tr(), style: TextStyle(color: Colors.white70)),
              ),
            ],
          ),
          SizedBox(height: 4),
          Text("${p.baseCoins} base • ${p.promoCoins} promo",
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          SizedBox(height: 2),
          Text("Still earnable today: ${p.dailyCapRemaining}",
              style: TextStyle(color: Colors.cyanAccent, fontSize: 13)),
          if (p.vipActive) ...[
            SizedBox(height: 10),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFFF5C542), Color(0xFFE8A317)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text("👑 VIP active${p.vipExpiresAt != null ? ' • until ${p.vipExpiresAt!.substring(0, 10)}' : ''}",
                  style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _checkinCard(BuildContext context, CoinProvider p) {
    dynamic checkin;
    for (final t in p.tasks) {
      if (t is Map && t['key'] == 'daily_checkin') checkin = t;
    }
    if (checkin == null) return SizedBox.shrink();
    final progress = checkin['progress'] is Map ? checkin['progress'] : {};
    final streak = progress['streak'] ?? 0;
    final next = progress['next_reward'] ?? checkin['coins'] ?? 5;
    final done = checkin['state'] == 'done';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Text("📅", style: TextStyle(fontSize: 36)),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Daily check-in".tr(),
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  SizedBox(height: 2),
                  Text("Come back every day — streaks pay more. One miss is protected.",
                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                  SizedBox(height: 10),
                  Row(
                    children: List.generate(7, (i) {
                      final on = streak >= i + 1;
                      return Container(
                        margin: EdgeInsets.only(right: 6),
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: on ? Color(0xFFF5C542) : Colors.transparent,
                          border: Border.all(color: on ? Colors.transparent : Colors.grey),
                        ),
                        child: Text("${i + 1}",
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: on ? Colors.black87 : Colors.grey)),
                      );
                    }),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            done
                ? Text("✓ Checked in",
                    style: TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold))
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFF5C542),
                      foregroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    onPressed: () => _claimCheckin(p),
                    child: Text("+${next}"),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _earnEntry(BuildContext context, CoinProvider p) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Text("🎁", style: TextStyle(fontSize: 28)),
        title: Text("Earn coins".tr(), style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("Tasks, offers and surveys — up to ${p.dailyCapRemaining} coins today"),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CoinTasksScreen()),
        ),
      ),
    );
  }

  Widget _walls(BuildContext context, CoinProvider p) {
    final walls = p.offerwalls.entries
        .where((e) => e.value is Map && e.value['enabled'] == true && (e.value['wall_url'] ?? '').toString().isNotEmpty)
        .toList();
    if (walls.isEmpty) return SizedBox.shrink();

    final labels = {'adgem': 'AdGem offers', 'pubscale': 'PubScale offers', 'cpx': 'CPX surveys'};
    final icons = {'adgem': '🎁', 'pubscale': '🎁', 'cpx': '📋'};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Offers & surveys".tr(),
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        SizedBox(height: 4),
        Text("Complete partner offers — coins land automatically.",
            style: TextStyle(color: Colors.grey, fontSize: 13)),
        SizedBox(height: 10),
        Row(
          children: walls.map((e) {
            return Expanded(
              child: Card(
                margin: EdgeInsets.only(right: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _toast("Opening ${labels[e.key] ?? e.key}…"),
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(icons[e.key] ?? '🎁', style: TextStyle(fontSize: 26)),
                        SizedBox(height: 6),
                        Text(labels[e.key] ?? e.key,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text("Open wall →", style: TextStyle(color: Colors.amber, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _vipPlans(BuildContext context, CoinProvider p) {
    if (p.vipPlans.isEmpty) return SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("VIP passes".tr(), style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        SizedBox(height: 4),
        Text("One pass, everything unlocked. Renewing stacks.",
            style: TextStyle(color: Colors.grey, fontSize: 13)),
        SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: p.vipPlans.entries.map((e) {
            final plan = e.value is Map ? e.value : {};
            final popular = (plan['days'] ?? 0) >= 30;
            return Expanded(
              child: Card(
                margin: EdgeInsets.only(right: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: popular ? BorderSide(color: Color(0xFFF5C542), width: 1.5) : BorderSide.none,
                ),
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (popular)
                        Text("POPULAR",
                            style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold)),
                      Text("${plan['label'] ?? e.key}",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text("${plan['days'] ?? ''} days of full access",
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                      SizedBox(height: 8),
                      Text("🪙 ${plan['coins'] ?? 0}",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFF5C542),
                            foregroundColor: Colors.black87,
                          ),
                          onPressed: () async {
                            final res = await p.buyVip(e.key);
                            _toast(res['success'] == true
                                ? "VIP active until ${res['expires_at'] ?? ''} 👑"
                                : (res['message']?.toString() ?? 'Could not buy VIP.'));
                          },
                          child: Text("Buy with coins".tr()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _leaderboardPreview(BuildContext context, CoinProvider p) {
    final lb = p.leaderboard;
    if (lb == null) return SizedBox.shrink();
    final week = lb['week'] is List ? lb['week'] as List : [];
    final mine = lb['mine'] is Map ? lb['mine'] : {};
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Text("🏆", style: TextStyle(fontSize: 28)),
        title: Text("Top earners".tr(), style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(week.isNotEmpty
            ? "#1 ${week[0]['name'] ?? ''} • ${week[0]['total'] ?? 0} coins this week"
            : "No earners yet this week"),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CoinLeaderboardScreen()),
        ),
      ),
    );
  }

  Widget _history(BuildContext context, CoinProvider p) {
    if (p.history.isEmpty) return SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Coin history".tr(), style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: p.history.take(15).map<Widget>((h) {
              final amt = h is Map ? (h['coin_amount'] ?? 0) : 0;
              final positive = (amt is num ? amt : 0) >= 0;
              return ListTile(
                dense: true,
                title: Text("${h['log'] ?? h['source'] ?? ''}",
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text("${h['created_at'] ?? ''}"),
                trailing: Text("${positive ? '+' : ''}$amt",
                    style: TextStyle(
                        color: positive ? Colors.cyan : Colors.red,
                        fontWeight: FontWeight.bold)),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
