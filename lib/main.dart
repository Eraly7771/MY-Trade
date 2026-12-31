import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

void main() => runApp(const MeTradeApp());

class MeTradeApp extends StatelessWidget {
  const MeTradeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ME Trade',
      theme: ThemeData.dark(),
      home: const HomePage(),
    );
  }
}

class Coin {
  final String symbol;
  double price = 0;
  double change = 0;
  Coin(this.symbol);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool botOn = false;
  bool loading = true;
  String error = '';
  final coins = [Coin('BTC'), Coin('ETH'), Coin('SOL'), Coin('BNB')];
  Timer? timer;

  @override
  void initState() {
    super.initState();
    loadPrices();
    timer = Timer.periodic(const Duration(seconds: 5), (_) => loadPrices());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> loadPrices() async {
    try {
      final client = HttpClient();
      for (final coin in coins) {
        final uri = Uri.parse(
            'https://api.binance.com/api/v3/ticker/24hr?symbol=${coin.symbol}USDT');
        final req = await client.getUrl(uri);
        final res = await req.close();
        final body = await res.transform(utf8.decoder).join();
        final data = jsonDecode(body);
        coin.price = double.parse(data['lastPrice']);
        coin.change = double.parse(data['priceChangePercent']);
      }
      client.close();
      if (mounted) {
        setState(() {
          loading = false;
          error = '';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'Интернет жок же Binance жооп бербеди';
        });
      }
    }
  }

  String fmt(double v) {
    if (v >= 1000) return '\$${v.toStringAsFixed(0)}';
    if (v >= 10) return '\$${v.toStringAsFixed(2)}';
    return '\$${v.toStringAsFixed(3)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1220),
        title: const Text('ME Trade'),
        actions: [
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('ТЕСТ', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Баланс', style: TextStyle(color: Colors.grey)),
            const Text('\$1,000.00',
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
            const Text('Тест режими, чыныгы акча эмес',
                style: TextStyle(color: Colors.orange)),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: botOn ? Colors.red : Colors.green,
                padding: const EdgeInsets.all(16),
              ),
              onPressed: () => setState(() => botOn = !botOn),
              child: Text(botOn ? 'Ботту өчүрүү' : 'Ботту күйгүзүү'),
            ),
            const SizedBox(height: 24),
            const Text('Чыныгы баалар',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (loading) const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            ),
            if (error.isNotEmpty) Padding(
              padding: const EdgeInsets.all(12),
              child: Text(error, style: const TextStyle(color: Colors.red)),
            ),
            ...coins.map((c) => Card(
                  child: ListTile(
                    title: Text('${c.symbol}/USDT'),
                    subtitle: Text(
                      '${c.change >= 0 ? '+' : ''}${c.change.toStringAsFixed(2)}% 24 саатта',
                      style: TextStyle(
                          color: c.change >= 0 ? Colors.green : Colors.red),
                    ),
                    trailing: Text(fmt(c.price),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
