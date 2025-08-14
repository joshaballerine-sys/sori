import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const InvestAi());

class InvestAi extends StatelessWidget {
  const InvestAi({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'InvestAi',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF2E7D32)),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? email;
  double balance = 0;
  DateTime? depositAt;
  int referrals = 0;
  String myCode = "INV${100000 + Random().nextInt(899999)}";

  double currentRewardPercent() {
    if (referrals <= 0) return 0;
    final p = 20 + (referrals - 1) * 5;
    return p > 70 ? 70 : p.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final lockedUntil = depositAt == null ? null : depositAt!.add(const Duration(days: 30));
    return Scaffold(
      appBar: AppBar(title: const Text('InvestAi')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Row(
              children: [
                Expanded(child: Text('Welcome, ${email ?? "Guest"}', style: const TextStyle(fontSize: 18))),
                IconButton(
                  onPressed: () async {
                    final res = await showDialog<String>(context: context, builder: (ctx){
                      final c = TextEditingController(text: email ?? '');
                      return AlertDialog(
                        title: const Text('Sign in (Email)'),
                        content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Email')),
                        actions: [
                          TextButton(onPressed: ()=> Navigator.pop(ctx), child: const Text('Cancel')),
                          FilledButton(onPressed: ()=> Navigator.pop(ctx, c.text.trim()), child: const Text('OK')),
                        ],
                      );
                    });
                    if (res != null && res.isNotEmpty) setState(()=> email = res);
                  },
                  icon: const Icon(Icons.person),
                )
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Portfolio Value', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('\$${balance.toStringAsFixed(2)}', style: const TextStyle(fontSize: 28)),
                    if (lockedUntil != null) ...[
                      const SizedBox(height: 8),
                      Text('Locked until: ${lockedUntil.toIso8601String().split("T").first}'),
                      const SizedBox(height: 8),
                      const Text('Funds locked 30 days. Early withdrawal = principal only, no yield.'),
                      const SizedBox(height: 8),
                      const Text('All rewards/yields are display-only; not withdrawable.'),
                    ]
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: FilledButton(
                  onPressed: () async {
                    final amount = await _enterAmount(context);
                    if (amount != null) {
                      setState(() {
                        balance += amount;
                        depositAt = DateTime.now();
                      });
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deposit recorded (display only).')));
                    }
                  },
                  child: const Text('Deposit'),
                )),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton(onPressed: (){}, child: const Text('Withdraw'))),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Referrals'),
              subtitle: Text('Count: $referrals | Current reward: ${currentRewardPercent().toStringAsFixed(0)}% (1st 20%, +5% each to 70%)'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final added = await _addReferral(context);
                if (added != null && added > 0) setState(()=> referrals += added);
              },
            ),
            const SizedBox(height: 8),
            SelectableText('Your code: $myCode'),
            const SizedBox(height: 24),
            Center(child: TextButton(
              onPressed: (){
                final support = 'nimafarzadi21@gmail.com';
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Support: $support')));
              },
              child: const Text('Support Email'),
            ))
          ],
        ),
      ),
      floatingActionButton: (depositAt != null) ? FloatingActionButton.extended(
        onPressed: (){ setState(()=> balance *= 1.03); },
        label: const Text('Apply daily 3% (display)'),
        icon: const Icon(Icons.trending_up),
      ) : null,
    );
  }

  Future<double?> _enterAmount(BuildContext ctx) async {
    final c = TextEditingController();
    return showDialog<double>(context: ctx, builder: (d){
      return AlertDialog(
        title: const Text('Deposit (USD)'),
        content: TextField(controller: c, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount')),
        actions: [
          TextButton(onPressed: ()=> Navigator.pop(d), child: const Text('Cancel')),
          FilledButton(onPressed: (){
            final v = double.tryParse(c.text);
            Navigator.pop(d, v);
          }, child: const Text('OK')),
        ],
      );
    });
  }

  Future<int?> _addReferral(BuildContext ctx) async {
    final c = TextEditingController(text: '1');
    return showDialog<int>(context: ctx, builder: (d){
      return AlertDialog(
        title: const Text('Add referrals'),
        content: TextField(controller: c, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'How many new referrals?')),
        actions: [
          TextButton(onPressed: ()=> Navigator.pop(d), child: const Text('Cancel')),
          FilledButton(onPressed: (){
            final v = int.tryParse(c.text);
            Navigator.pop(d, v);
          }, child: const Text('OK')),
        ],
      );
    });
  }
}
