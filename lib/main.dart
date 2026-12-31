import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark()
          .copyWith(scaffoldBackgroundColor: const Color(0xFF050D0A)),
      home: const HomePage());
}

class Coin {
  final String symbol, name;
  double price = 0, change = 0;
  Coin(this.symbol, this.name);
}

class Pos {
  final String symbol;
  final bool isLong;
  final double entry;
  Pos(this.symbol, this.isLong, this.entry);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _S();
}

class _S extends State<HomePage> {
  int page = 0, wins = 0;
  bool botOn = false, sound = true, notice = true;
  double balance = 1000;
  Pos? pos;
  final history = <String>[];
  final coins = [
    Coin('BTC', 'Bitcoin'), Coin('ETH', 'Ethereum'), Coin('BNB', 'BNB'),
    Coin('SOL', 'Solana'), Coin('XRP', 'XRP'),
  ];

  @override
  void initState() {
    super.initState();
    load();
    Timer.periodic(const Duration(seconds: 10), (_) => load());
  }

  Coin of(String s) => coins.firstWhere((c) => c.symbol == s);

  double pnl() {
    if (pos == null) return 0;
    final d = (of(pos!.symbol).price - pos!.entry) / pos!.entry;
    return 100 * (pos!.isLong ? d : -d);
  }

  void checkBot() {
    if (!botOn || coins[0].price == 0) return;
    if (pos == null) {
      final s = [...coins]..sort((a, b) => b.change.abs().compareTo(a.change.abs()));
      pos = Pos(s.first.symbol, s.first.change >= 0, s.first.price);
    } else if (pnl() >= 2 || pnl() <= -1) {
      final p = pnl();
      balance += p;
      if (p > 0) wins++;
      history.insert(0, '${pos!.symbol} ${pos!.isLong ? "ЛОНГ" : "ШОРТ"} ${p >= 0 ? "+" : ""}${p.toStringAsFixed(2
