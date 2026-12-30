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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool botOn = false;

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
            const Text('+\$24.50 бүгүн', style: TextStyle(color: Colors.green)),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                title: const Text('BTC/USDT'),
                subtitle: const Text('Ачык позиция жок'),
                trailing: Text(botOn ? 'Бот иштеп атат' : 'Бот өчүк'),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: botOn ? Colors.red : Colors.green,
                padding: const EdgeInsets.all(16),
              ),
              onPressed: () => setState(() => botOn = !botOn),
              child: Text(botOn ? 'Ботту өчүрүү' : 'Ботту күйгүзүү'),
            ),
            const SizedBox(height: 24),
            const Text('Акыркы сигналдар',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const ListTile(title: Text('ETH/USDT'), subtitle: Text('Лонг сигналы')),
            const ListTile(title: Text('SOL/USDT'), subtitle: Text('Күтүүдө')),
            const ListTile(title: Text('BNB/USDT'), subtitle: Text('Сигнал жок')),
          ],
        ),
      ),
    );
  }
}
