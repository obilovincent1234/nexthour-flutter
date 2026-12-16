import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

import '/providers/coin_provider.dart';
import '/ui/shared/appbar.dart';

/// Earn coins: task list with claim buttons, progress bars, lock reasons.
/// Mirrors the website Earn section.
class CoinTasksScreen extends StatefulWidget {
  @override
  CoinTasksScreenState createState() => CoinTasksScreenState();
}

class CoinTasksScreenState extends State<CoinTasksScreen> {
  final TextEditingController _inviteeController = TextEditingController();
  String? _claimingKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CoinProvider>(context, listen: false).fetchTasks();
    });
  }

  @override
  void dispose() {
    _inviteeController.dispose();
    super.dispose();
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

  String _lockText(dynamic task) {
    switch (task['reason']) {
      case 'watch_more':
        return "Watch more to unlock";
      case 'incomplete_profile':
        return "Add mobile, date of birth and avatar";
      case 'rent_first':
        return "Rent any title with coins first";
      case 'already_checked_in':
        return "Checked in today";
      default:
        return "Locked";
    }
  }

  Future<void> _claim(CoinProvider p, dynamic task) async {
    final key = task['key']?.toString() ?? '';
    int? inviteeId;
    if (key == 'invite_friend') {
      inviteeId = int.tryParse(_inviteeController.text.trim());
      if (inviteeId == null) {
        _toast("Enter your friend's user ID");
        return;
      }
    }
    setState(() => _claimingKey = key);
    final res = await p.claimTask(key, inviteeId: inviteeId);
    setState(() => _claimingKey = null);
    if (!mounted) return;
    if (res['success'] == true) {
      _toast("+${res['earned']} coins! 🪙");
      p.fetchBalance();
    } else {
      _toast(res['message']?.toString() ?? 'Task not claimable yet.');
    }
  }

  IconData _iconFor(String key) {
    switch (key) {
      case 'daily_checkin':
        return Icons.calendar_month;
      case 'watch_15m':
        return Icons.play_circle_outline;
      case 'watch_60m':
        return Icons.movie_outlined;
      case 'profile_complete':
        return Icons.person_outline;
      case 'invite_friend':
        return Icons.group_outlined;
      case 'first_rental':
        return Icons.movie_outlined;
      default:
        return Icons.star_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Provider.of<CoinProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Earn coins".tr()),
        centerTitle: true,
        backgroundColor: Theme.of(context).primaryColorDark,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await p.fetchTasks();
          await p.fetchBalance();
        },
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("🪙 ${p.coins} coins",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("Today: +${p.dailyCapRemaining} left",
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
            SizedBox(height: 16),
            ...p.tasks.map((t) => _taskCard(context, p, t)).toList(),
            if (p.tasks.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: Text("No tasks available right now.")),
              ),
            SizedBox(height: 12),
            Text("Earned coins are promotional and expire after 30 days — spend them first.",
                style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _taskCard(BuildContext context, CoinProvider p, dynamic task) {
    if (task is! Map) return SizedBox.shrink();
    final key = task['key']?.toString() ?? '';
    final state = task['state']?.toString() ?? 'locked';
    final done = state == 'done';
    final claimable = state == 'claimable';
    final progress = task['progress'] is Map ? task['progress'] : {};
    final busy = _claimingKey == key;

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: Colors.amber.withOpacity(0.15),
              child: Icon(_iconFor(key), color: Colors.amber),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${task['label'] ?? key}",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 2),
                  Text("+${task['coins'] ?? 0} promo coins",
                      style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  if (progress.containsKey('have_minutes'))
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("${progress['have_minutes']} / ${progress['need_minutes']} min watched today",
                            style: TextStyle(color: Colors.grey, fontSize: 13)),
                        SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: ((progress['have_minutes'] ?? 0) /
                                  ((progress['need_minutes'] ?? 1) as num))
                              .clamp(0.0, 1.0)
                              .toDouble(),
                          backgroundColor: Colors.grey.withOpacity(0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF5C542)),
                        ),
                      ],
                    )
                  else if (progress.containsKey('streak'))
                    Text("Streak: ${progress['streak']} days • next: +${progress['next_reward']}",
                        style: TextStyle(color: Colors.grey, fontSize: 13))
                  else if (claimable && key == 'invite_friend')
                    Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: TextField(
                        controller: _inviteeController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: "Friend's user ID",
                          isDense: true,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    )
                  else if (!done && !claimable)
                    Text(_lockText(task),
                        style: TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),
            SizedBox(width: 8),
            if (done)
              Text("✓ Done", style: TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold))
            else if (claimable)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFF5C542),
                  foregroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: busy ? null : () => _claim(p, task),
                child: busy
                    ? SizedBox(
                        width: 16, height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text("Claim"),
              )
            else
              Text("🔒", style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
