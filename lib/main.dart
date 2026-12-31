import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
void main() => runApp(const MyApp());
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext c) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(), home: const Home());
}
class Pos { String s; bool l; double e; Pos(this.s, this.l, this.e); }
class Home extends StatefulWidget {
  const Home({super.key});
  @override State<Home> createState() => _HomeState();
}class _HomeState extends State<Home> {
  double balance = 1248.56, price = 69875;
  bool botOn = false;
  String symbol = 'BTC';
  Pos? pos;
  List<String> history = [];
  final rnd = Random();
  final Map<String, double> prices = {
    'BTC': 69875, 'ETH': 3500, 'SOL': 170,
    'BNB': 600, 'XRP': 0.6};
  @override void initState() {
    super.initState();
    Timer.periodic(const Duration(seconds: 2), (_) => load());
  }
  void load() {
    setState(() {
      prices.updateAll((k, v) =>
        v * (1 + (rnd.nextDouble() - 0.5) / 100));
      price = prices[symbol]!;
    });
    if (botOn) checkBot();
  }  void checkBot() {
    if (pos == null) {
      setState(() => pos = Pos(symbol, rnd.nextBool(), price));
      return;
    }
    double ch = (price - pos!.e) / pos!.e * 100;
    if (!pos!.l) ch = -ch;
    if (ch >= 0.5 || ch <= -0.3) {
      double p = balance * ch / 100;
      setState(() {
        balance += p;
        history.insert(0, pos!.s + '/USDT|' +
          (pos!.l ? 'ЛОНГ' : 'ШОРТ') + '|' +
          p.toStringAsFixed(2));
        pos = null;
      });
    }
  }
  Widget card(Widget w) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFF12261C),
      borderRadius: BorderRadius.circular(20)),
    child: w);  @override Widget build(BuildContext c) {
    double pnl = 0;
    if (pos != null) {
      pnl = (price - pos!.e) / pos!.e * 100;
      if (!pos!.l) pnl = -pnl;
    }
    return Scaffold(
      backgroundColor: const Color(0xFF08130E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('ME TRADE',
          style: TextStyle(color: Colors.greenAccent,
            fontWeight: FontWeight.bold))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [
              Color(0xFF14532D), Color(0xFF052E16)]),
            borderRadius: BorderRadius.circular(24)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          const Text('Жалпы баланс',
            style: TextStyle(color: Colors.white70)),
          Text('\$' + balance.toStringAsFixed(2),
            style: const TextStyle(fontSize: 34,
              fontWeight: FontWeight.bold)),
          const Text('Бүгүнкү киреше',
            style: TextStyle(color: Colors.greenAccent)),
        ])),
        const SizedBox(height: 14),        Wrap(spacing: 8, children: prices.keys.map((s) =>
          ChoiceChip(label: Text(s),
            selected: symbol == s,
            selectedColor: Colors.green,
            onSelected: (_) => setState(() {
              symbol = s; price = prices[s]!;
            }))).toList()),
        const SizedBox(height: 14),
        card(pos == null
          ? const Text('Активдүү позиция жок',
              style: TextStyle(fontSize: 18))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
          const Text('Активдүү позиция',
            style: TextStyle(color: Colors.white70)),
          Text(pos!.s + '/USDT  ' +
            (pos!.l ? 'ЛОНГ' : 'ШОРТ'),
            style: const TextStyle(fontSize: 22,
              fontWeight: FontWeight.bold)),
          Text('Кирүү: \$' + pos!.e.toStringAsFixed(2) +
            '  Азыр: \$' + price.toStringAsFixed(2)),
          Text('PNL: ' + pnl.toStringAsFixed(2) + '%',
            style: TextStyle(
              color: pnl >= 0
                ? Colors.greenAccent : Colors.redAccent,
              fontSize: 18)),
        ])),
        const SizedBox(height: 14),        SizedBox(width: double.infinity, height: 54,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                botOn ? Colors.red : Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16))),
            onPressed: () =>
              setState(() => botOn = !botOn),
            child: Text(
              botOn ? 'Ботту токтотуу' : 'Ботту иштетүү',
              style: const TextStyle(fontSize: 18,
                color: Colors.white)))),
        const SizedBox(height: 18),
        const Text('Акыркы сигналдар',
          style: TextStyle(fontSize: 20,
            fontWeight: FontWeight.bold)),
        Expanded(child: history.isEmpty
          ? const Center(
              child: Text('Азырынча сигнал жок'))
          : ListView.builder(
              itemCount: history.length,
              itemBuilder: (c, i) {
          var a = history[i].split('|');
          double p = double.parse(a[2]);
          return ListTile(
            title: Text(a[0]),
            subtitle: Text(a[1]),
            trailing: Text(
              (p >= 0 ? '+' : '') + a[2] + ' \$',
              style: TextStyle(color: p >= 0
                ? Colors.greenAccent
                : Colors.redAccent)));
        })),
      ])),
    );
  }
}
