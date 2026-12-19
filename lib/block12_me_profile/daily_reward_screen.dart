import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'me_profile_state_store.dart';
import 'settings_hub_store.dart';

class DailyRewardScreen extends StatefulWidget {
  const DailyRewardScreen({super.key});

  @override
  State<DailyRewardScreen> createState() => _DailyRewardScreenState();
}

class _DailyRewardScreenState extends State<DailyRewardScreen> {
  static const String _prefsKey = 'fizz_daily_rewards_v1';

  final MeProfileStateStore _profileStore = MeProfileStateStore.instance;
  final SettingsHubStore _hubStore = SettingsHubStore.instance;

  final List _tasks = [
    {
      'id': 'wish_gifts_3',
      'title': 'Send wish gifts to 3 girls in live room',
      'target': 3,
      'current': 0,
      'reward': 20,
      'claimed': false,
      'icon': Icons.card_giftcard,
      'color': Color(0xFFE94057),
    },
    {
      'id': 'private_call_1',
      'title': 'Private Call with 1 girls',
      'target': 1,
      'current': 0,
      'reward': 60,
      'claimed': false,
      'icon': Icons.call,
      'color': Color(0xFFEC4899),
    },
    {
      'id': 'stay_chat_5m',
      'title': 'Stay in chat room 5 min',
      'target': 5,
      'current': 0,
      'reward': 30,
      'claimed': false,
      'icon': Icons.forum,
      'color': Color(0xFF8B5CF6),
    },
  ];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedTasks();
  }

  Future _loadSavedTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final todayKey = _todayStamp();
      final raw = prefs.getString(_prefsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map && decoded['date'] == todayKey) {
          final savedTasks = decoded['tasks'];
          if (savedTasks is Map) {
            for (var i = 0; i < _tasks.length; i++) {
              final task = _tasks[i];
              final id = '${task['id']}';
              final entry = savedTasks[id];
              if (entry is Map) {
                final target = (task['target'] as int);
                final cur = (entry['current'] is int)
                    ? (entry['current'] as int)
                    : 0;
                task['current'] = cur > target ? target : cur;
                task['claimed'] = entry['claimed'] == true;
              }
            }
          }
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future _saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final taskMap = {};
      for (var i = 0; i < _tasks.length; i++) {
        final task = _tasks[i];
        taskMap['${task['id']}'] = {
          'current': task['current'],
          'claimed': task['claimed'],
        };
      }
      await prefs.setString(
        _prefsKey,
        jsonEncode({
          'date': _todayStamp(),
          'tasks': taskMap,
        }),
      );
    } catch (_) {}
  }

  String _todayStamp() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Future _onGoTaskPressed(int index) async {
    final task = _tasks[index];
    if (task['claimed'] == true) return;

    final int target = task['target'] as int;
    final int reward = task['reward'] as int;

    setState(() {
      task['current'] = target;
      task['claimed'] = true;
    });

    // Directly credit diamonds/gems to the user's account
    _profileStore.addGems(reward);
    _hubStore.triggerAlertFeedback(playSound: true, vibrate: true);
    await _saveTasks();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Task cleared! +$reward Diamonds credited to your account.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF8F7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'Reward',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          AnimatedBuilder(
            animation: _profileStore,
            builder: (context, _) {
              return Container(
                margin: const EdgeInsets.only(right: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEFEA),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.diamond,
                      size: 16,
                      color: Color(0xFFE94057),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_profileStore.gemsBalance}',
                      style: const TextStyle(
                        color: Color(0xFFE94057),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                const Text(
                  'Daily reward',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                ...List.generate(_tasks.length, (index) {
                  final task = _tasks[index];
                  final bool claimed = task['claimed'] == true;
                  final int current = task['current'] as int;
                  final int target = task['target'] as int;
                  final int reward = task['reward'] as int;
                  final Color accent = task['color'] as Color;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            task['icon'] as IconData,
                            color: accent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${task['title']} ($current/$target)',
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.diamond,
                                    size: 14,
                                    color: Color(0xFFE94057),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '+$reward',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 34,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: claimed
                                  ? const Color(0xFFE5E7EB)
                                  : const Color(0xFFF6D7C3),
                              foregroundColor:
                                  claimed ? Colors.black54 : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 18),
                            ),
                            onPressed:
                                claimed ? null : () => _onGoTaskPressed(index),
                            child: Text(
                              claimed ? 'Done' : 'Go',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
                            
                          
                        
                      
                    
                  
                
              
            
    
  
