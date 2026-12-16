import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import '/common/apipath.dart';
import '/common/global.dart';
import 'package:http/http.dart' as http;

/// Coin economy state (balance, tasks, leaderboard) for the Flutter app.
/// Mirrors CoinService payloads from the Laravel API (steps 1-5).
class CoinProvider with ChangeNotifier {
  bool _loading = false;
  bool get loading => _loading;

  int coins = 0;
  int baseCoins = 0;
  int promoCoins = 0;
  String? promoExpiresAt;
  bool vipActive = false;
  String? vipExpiresAt;
  int movieCoins = 30;
  int episodeCoins = 10;
  int rentalHours = 48;
  Map<String, dynamic> vipPlans = {};
  Map<String, dynamic> offerwalls = {};

  List<dynamic> tasks = [];
  int dailyCapRemaining = 0;
  List<dynamic> history = [];

  Map<String, dynamic>? leaderboard;
  String? errorMessage;

  Future<Map<String, String>> _headers() async {
    var token = await storage.read(key: "authToken");
    return {
      "Content-Type": "application/x-www-form-urlencoded",
      HttpHeaders.authorizationHeader: "Bearer $token",
    };
  }

  void _applyCoins(Map<String, dynamic>? c) {
    if (c == null) return;
    coins = (c['coins'] ?? 0) is int ? c['coins'] : int.tryParse('${c['coins'] ?? 0}') ?? 0;
    baseCoins = int.tryParse('${c['coin_balance'] ?? 0}') ?? 0;
    promoCoins = int.tryParse('${c['coin_promo_balance'] ?? 0}') ?? 0;
    promoExpiresAt = c['coin_promo_expires_at']?.toString();
    final vip = c['vip'];
    if (vip is Map) {
      vipActive = vip['active'] == true;
      vipExpiresAt = vip['expires_at']?.toString();
    }
    movieCoins = int.tryParse('${c['movie_coins'] ?? 30}') ?? 30;
    episodeCoins = int.tryParse('${c['episode_coins'] ?? 10}') ?? 10;
    rentalHours = int.tryParse('${c['rental_hours'] ?? 48}') ?? 48;
    if (c['vip_plans'] is Map) vipPlans = Map<String, dynamic>.from(c['vip_plans']);
    if (c['offerwalls'] is Map) offerwalls = Map<String, dynamic>.from(c['offerwalls']);
  }

  Future<bool> fetchBalance() async {
    _loading = true;
    notifyListeners();
    try {
      final res = await http.get(Uri.parse(APIData.coinBalance), headers: await _headers());
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (data is Map && data['coins'] is Map) _applyCoins(Map<String, dynamic>.from(data['coins']));
        if (data is Map && data['history'] is List) history = data['history'];
        errorMessage = null;
        _loading = false;
        notifyListeners();
        return true;
      }
      errorMessage = 'Could not load your coins.';
    } catch (e) {
      errorMessage = 'Network error. Coins unavailable.';
    }
    _loading = false;
    notifyListeners();
    return false;
  }

  Future<bool> fetchTasks() async {
    try {
      final res = await http.get(Uri.parse(APIData.coinTasks), headers: await _headers());
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (data is Map) {
          if (data['tasks'] is List) tasks = data['tasks'];
          dailyCapRemaining = int.tryParse('${data['daily_earn_cap_remaining'] ?? 0}') ?? 0;
          if (data['coins'] is Map) _applyCoins(Map<String, dynamic>.from(data['coins']));
        }
        notifyListeners();
        return true;
      }
    } catch (e) {
      // Tasks are best-effort; balance/history still usable.
    }
    return false;
  }

  Future<bool> fetchLeaderboard() async {
    try {
      final res = await http.get(Uri.parse(APIData.coinLeaderboard), headers: await _headers());
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (data is Map && data['leaderboard'] is Map) {
          leaderboard = Map<String, dynamic>.from(data['leaderboard']);
        }
        notifyListeners();
        return true;
      }
    } catch (e) {}
    return false;
  }

  Future<Map<String, dynamic>> _post(String url, Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse(url),
      headers: await _headers(),
      body: body.map((k, v) => MapEntry(k, '$v')),
    );
    final data = json.decode(res.body);
    return data is Map ? Map<String, dynamic>.from(data) : {'success': false};
  }

  Future<Map<String, dynamic>> claimTask(String taskKey, {int? inviteeId}) async {
    final body = <String, dynamic>{'task_key': taskKey};
    if (inviteeId != null) body['invitee_id'] = inviteeId;
    final data = await _post(APIData.coinClaimTask, body);
    if (data['coins'] is Map) _applyCoins(Map<String, dynamic>.from(data['coins']));
    if (data['tasks'] is List) tasks = data['tasks'];
    notifyListeners();
    return data;
  }

  Future<Map<String, dynamic>> rentMovie(int movieId) async {
    final data = await _post(APIData.coinRentMovie, {'movie_id': movieId});
    if (data['coins'] is Map) _applyCoins(Map<String, dynamic>.from(data['coins']));
    notifyListeners();
    return data;
  }

  Future<Map<String, dynamic>> rentEpisode(int seasonId) async {
    final data = await _post(APIData.coinRentEpisode, {'season_id': seasonId});
    if (data['coins'] is Map) _applyCoins(Map<String, dynamic>.from(data['coins']));
    notifyListeners();
    return data;
  }

  Future<Map<String, dynamic>> buyVip(String planKey) async {
    final data = await _post(APIData.coinBuyVip, {'plan_key': planKey});
    if (data['coins'] is Map) _applyCoins(Map<String, dynamic>.from(data['coins']));
    notifyListeners();
    return data;
  }
}
