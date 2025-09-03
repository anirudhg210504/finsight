import 'package:flutter/material.dart';

class TransactionsTab extends StatelessWidget {
  const TransactionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Transactions"),
        backgroundColor: const Color(0xFF006241),
      ),
      body: const Center(
        child: Text(
          "Your transactions will appear here.",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
