import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const Home(),
    );
  }
}

class Pos {
  String symbol;
  bool isLong;
  double entry;
  Pos(this.symbol, this.isLong, this.entry);
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  double balance = 1000;
  bool botOn = false;
  String symbol = 'BTC';
  double price = 67000;
  Pos? pos;
  List<String> history = [];
  final rnd = Random();

  final Map<String, double> prices = {
    'BTC': 67000,
    'ETH': 3500,
    'SOL': 170,
    'BNB': 600,
    'XRP': 0.6,
  };

  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(seconds: 2), (_) => load());
  }

  void load() {
    setState(() {
      prices.updateAll((k, v) => v * (1 + (rnd.nextDouble() - 0.5) / 100));
      price = prices[symbol]!;
    });
    if (botOn) checkBot();
  }

  void checkBot() {
    if (pos == null) {
      bool isLong = rnd.nextBool();
      setState(() {
        pos = Pos(symbol, isLong, price);
      });
      return;
    }
    double change = (price - pos!.entry) / pos!.entry * 100;
    if (!pos!.isLong) change = -change;
    if (change >= 0.5 || change <= -0.3) {
      double p =balance * change / 100;
      setState(() {
        balance += p;
        history.insert(0, pos!.symbol + ' ' + p.toStringAsFixed(2));
        pos = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double pnl = 0;
    if (pos != null) {
      pnl = (price - pos!.entry) / pos!.entry * 100;
      if (!pos!.isLong) pnl = -pnl;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('ME Trade')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Баланс: \$' + balance.toStringAsFixed(2),
                style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: prices.keys.map((s) {
                return ChoiceChip(
                  label: Text(s),
                  selected: symbol == s,
                  onSelected: (_) => setState(() {
                    symbol = s;
                    price = prices[s]!;
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(symbol + ': \$' + price.toStringAsFixed(2),
                style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 16),
            if (pos != null)
              Text(
                'Позиция: ' + pos!.symbol + ' ' +
                    (pos!.isLong ? 'ЛОНГ' : 'ШОРТ') + ' ' +
                    pnl.toStringAsFixed(2) + '%',
                style: const TextStyle(fontSize: 18),
              )
            else
              const Text('Позиция жок', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => setState(() => botOn = !botOn),
                child: Text(botOn ? 'Ботту өчүрүү' : 'Ботту күйгүзүү'),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Тарых:', style: TextStyle(fontSize: 18)),
            Expanded(
              child: ListView.builder(
                itemCount: history.length,
                itemBuilder: (c, i) => ListTile(title: Text(history[i])),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
