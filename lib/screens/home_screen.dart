import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sms_advanced/sms_advanced.dart';

import 'home_tab.dart';
import 'transactions_tab.dart';
import 'reports_tab.dart';
import 'profile_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  late final List<Widget> _tabs;

  // SMS
  final SmsReceiver _receiver = SmsReceiver();
  final SmsQuery _smsQuery = SmsQuery();
  List<SmsMessage> _smsList = [];
  bool _loadingSms = false;

  @override
  void initState() {
    super.initState();
    _tabs = [
      const HomeTab(),
      const TransactionsTab(),
      const ReportsTab(),
      const ProfileTab(),
      _buildSmsInboxScreen(), // initial placeholder
    ];
    _initSms();
  }

  Future<void> _initSms() async {
    var status = await Permission.sms.status;
    if (!status.isGranted) {
      status = await Permission.sms.request();
    }

    if (!status.isGranted) {
      debugPrint("❌ SMS permission denied!");
      setState(() => _loadingSms = false);
      return;
    }

    // Load SMS (incoming + past if available)
    _fetchSms();

    // Listen for new SMS
    _receiver.onSmsReceived?.listen((SmsMessage msg) {
      debugPrint("📩 New SMS from ${msg.address}: ${msg.body}");
      setState(() {
        _smsList.insert(0, msg); // newest first
        _tabs[4] = _buildSmsInboxScreen();
      });
    });
  }

  Future<void> _fetchSms() async {
    setState(() => _loadingSms = true);
    try {
      final messages = await _smsQuery.getAllSms;
      setState(() {
        _smsList = messages.reversed.toList(); // newest first
        _loadingSms = false;
        _tabs[4] = _buildSmsInboxScreen();
      });
      debugPrint("✅ Loaded ${messages.length} SMS messages");
    } catch (e) {
      debugPrint("❌ Failed to load SMS: $e");
      setState(() => _loadingSms = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF006241),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'Transactions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sms),
            label: 'SMS Inbox',
          ),
        ],
      ),
    );
  }

  Widget _buildSmsInboxScreen() {
    if (_loadingSms) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_smsList.isEmpty) {
      return const Center(
        child: Text(
          "No SMS messages found.\n"
              "On Android 10+ (including Android 15), only incoming messages may appear.",
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      itemCount: _smsList.length,
      itemBuilder: (context, index) {
        final sms = _smsList[index];
        return ListTile(
          title: Text(sms.address ?? "Unknown"),
          subtitle: Text(sms.body ?? ""),
          trailing: Text(
            sms.date != null ? sms.date!.toLocal().toString() : "",
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        );
      },
    );
  }
}
