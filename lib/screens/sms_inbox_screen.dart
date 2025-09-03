import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sms_advanced/sms_advanced.dart';

class SmsInboxScreen extends StatefulWidget {
  const SmsInboxScreen({super.key});

  @override
  State<SmsInboxScreen> createState() => _SmsInboxScreenState();
}

class _SmsInboxScreenState extends State<SmsInboxScreen> {
  final SmsQuery _smsQuery = SmsQuery();
  List<SmsMessage> _messages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    var status = await Permission.sms.status;
    if (!status.isGranted) {
      status = await Permission.sms.request();
    }

    if (status.isGranted) {
      _loadSms();
    } else {
      debugPrint("❌ SMS permission denied!");
      setState(() => _loading = false);
    }
  }

  Future<void> _loadSms() async {
    try {
      final messages = await _smsQuery.getAllSms;
      setState(() {
        _messages = messages.reversed.toList();
        _loading = false;
      });
      debugPrint("✅ Loaded ${messages.length} SMS messages");
    } catch (e) {
      debugPrint("❌ Failed to load SMS: $e");
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("SMS Inbox")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _messages.isEmpty
          ? const Center(
        child: Text(
          "No SMS messages found.\n"
              "On Android 10+ (including Android 15), only incoming messages may appear.",
          textAlign: TextAlign.center,
        ),
      )
          : ListView.builder(
        itemCount: _messages.length,
        itemBuilder: (context, index) {
          final sms = _messages[index];
          return ListTile(
            title: Text(sms.address ?? "Unknown"),
            subtitle: Text(sms.body ?? ""),
            trailing: Text(
              sms.date != null ? sms.date!.toLocal().toString() : "",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          );
        },
      ),
    );
  }
}
