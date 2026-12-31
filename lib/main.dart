import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF050D0A),
      ),
      home: const HomePage(),
    );
  }
}

class Coin {
  final String symbol, name;
  double price = 0, change = 0;
  Coin(this.symbol, this.name);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int page = 0;
  bool botOn = false;
  bool sound = true;
  bool notice = true;
  final coins = [
    Coin('BTC', 'Bitcoin'),
    Coin('ETH', 'Ethereum'),
    Coin('BNB', 'BNB'),
    Coin('SOL', 'Solana'),
    Coin('XRP', 'XRP'),
  ];

  @override
  void initState() {
    super.initState();
    loadPrices();
    Timer.periodic(const Duration(seconds: 10), (_) => loadPrices());
  }

  Future<void> loadPrices() async {
    try {
      final client = HttpClient();
      final req = await client.getUrl(Uri.parse(
          'https://api.binance.com/api/v3/ticker/24hr?symbols=%5B%22BTCUSDT%22,%22ETHUSDT%22,%22BNBUSDT%22,%22SOLUSDT%22,%22XRPUSDT%22%5D'));
      final res = await req.close();
      final text = await res.transform(utf8.decoder).join();
      final data = jsonDecode(text) as List;
      for (final item in data) {
        final sym = (item['symbol'] as String).replaceAll('USDT', '');
        final coin = coins.firstWhere((c) => c.symbol == sym);
        coin.price = double.parse(item['lastPrice']);
        coin.change = double.parse(item['priceChangePercent']);
      }
      if (mounted) setState(() {});
    } catch (_) {}
  }

  String money(double v) => v >= 100
      ? v.toStringAsFixed(2)
      : v.toStringAsFixed(4);

  Widget card(Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0C1D16),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF17382A)),
        ),
        child: child,
      );

  Widget coinRow(Coin c) {
    final up = c.change >= 0;
    return card(Row(children: [
      CircleAvatar(
        backgroundColor: const Color(0xFF123527),
        child: Text(c.symbol[0],
            style: const TextStyle(color: Color(0xFF00E676))),
      ),
      const SizedBox(width: 12),
      Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Text('${c.symbol}/USDT',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            Text(c.name, style: const TextStyle(color: Colors.grey)),
          ])),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: up ? const Color(0xFF06351F) : const Color(0xFF3A1111),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(up ? '↗ ЛОНГ' : '↘ ШОРТ',
            style: TextStyle(color: up ? Colors.greenAccent : Colors.redAccent)),
      ),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('\$${money(c.price)}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        Text('${up ? '+' : ''}${c.change.toStringAsFixed(2)}%',
            style: TextStyle(color: up ? Colors.greenAccent : Colors.redAccent)),
      ]),
    ]));
  }

  Widget homeTab() {
    final btc = coins[0];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        const Icon(Icons.show_chart, color: Color(0xFF00E676), size: 34),
        const SizedBox(width: 10),
        const Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text('ME Trade',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text('Крипто сатуу боту',
                  style: TextStyle(color: Colors.grey)),
            ])),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: const Color(0xFF06351F),
              borderRadius: BorderRadius.circular(10)),
          child: const Text('● Серверге кошулган',
              style: TextStyle(color: Colors.greenAccent, fontSize: 12)),
        ),
      ]),
      const SizedBox(height: 18),
      card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Жалпы баланс', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 6),
        const Text('1 000.00 USDT',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('▲ Тест режим', style: TextStyle(color: Colors.greenAccent)),
      ])),
      const Row(children: [
        Expanded(
            child: Text('Активдүү позиция',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        Text('0 ачык', style: TextStyle(color: Colors.greenAccent)),
      ]),
      const SizedBox(height: 10),
      card(botOn
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('BTC/USDT  •  \$${money(btc.price)}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Бот рынокту карап атат, сигнал күтүп атат...',
                  style: TextStyle(color: Colors.grey)),
            ])
          : const Text('Азыр ачык позиция жок. Ботту күйгүзсөң башталат.',
              style: TextStyle(color: Colors.grey))),
      card(Row(children: [
        const Icon(Icons.smart_toy, color: Color(0xFF00E676)),
        const SizedBox(width: 12),
        Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              const Text('Боттун абалы',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text(botOn ? '● Иштеп атат' : '● Өчүк',
                  style: TextStyle(
                      color: botOn ? Colors.greenAccent : Colors.grey)),
            ])),
        Switch(
            value: botOn,
            activeColor: const Color(0xFF00E676),
            onChanged: (v) => setState(() => botOn = v)),
      ])),
      Row(children: [
        Expanded(
            child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00C853),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.all(16)),
          onPressed: () => setState(() => botOn = true),
          icon: const Icon(Icons.power_settings_new),
          label: const Text('Ботту күйгүзүү'),
        )),
        const SizedBox(width: 10),
        Expanded(
            child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3A1111),
              foregroundColor: Colors.redAccent,
              padding: const EdgeInsets.all(16)),
          onPressed: () => setState(() => botOn = false),
          icon: const Icon(Icons.power_settings_new),
          label: const Text('Ботту өчүрүү'),
        )),
      ]),
      const SizedBox(height: 20),
      const Text('Акыркы сигналдар',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      ...coins.take(4).map(coinRow),
    ]);
  }

  Widget simpleTab(String title, List<Widget> children) =>
      ListView(padding: const EdgeInsets.all(16), children: [
        Text(title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ...children,
      ]);

  @override
  Widget build(BuildContext context) {
    final pages = [
      homeTab(),
      simpleTab('Сигналдар', coins.map(coinRow).toList()),
      simpleTab('Позициялар', [
        card(Text(botOn
            ? 'Бот сигнал күтүп атат, азыр ачык позиция жок.'
            : 'Ачык позиция жок. Башкы беттен ботту күйгүз.')),
      ]),
      simpleTab('Статистика', [
        card(const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Жалпы соода: 0'),
              SizedBox(height: 8),
              Text('Пайда: 0.00 USDT'),
              SizedBox(height: 8),
              Text('Уткан соода: 0%'),
            ])),
      ]),
      simpleTab('Жөндөө', [
        card(SwitchListTile(
          title: const Text('Үн'),
          value: sound,
          activeColor: const Color(0xFF00E676),
          onChanged: (v) => setState(() => sound = v),
        )),
        card(SwitchListTile(
          title: const Text('Билдирүүлөр'),
          value: notice,
          activeColor: const Color(0xFF00E676),
          onChanged: (v) => setState(() => notice = v),
        )),
        card(const Text('Режим: Тест (чыныгы акча эмес)')),
      ]),
    ];

    return Scaffold(
      body: SafeArea(child: pages[page]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: page,
        onTap: (i) => setState(() => page = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF07130E),
        selectedItemColor: const Color(0xFF00E676),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Башкы'),
          BottomNavigationBarItem(
              icon: Icon(Icons.show_chart), label: 'Сигналдар'),
          BottomNavigationBarItem(
              icon: Icon(Icons.swap_horiz), label: 'Позициялар'),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: 'Статистика'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: 'Жөндөө'),
        ],
      ),
    );
  }
}
