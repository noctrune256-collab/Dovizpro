import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/market_service.dart';

void main() => runApp(const DovizProApp());

const green = Color(0xFF48D7A2);
const navy = Color(0xFF0B1220);

class DovizProApp extends StatefulWidget {
  const DovizProApp({super.key});
  @override State<DovizProApp> createState() => _DovizProAppState();
}

class _DovizProAppState extends State<DovizProApp> {
  bool dark = true;
  @override void initState() { super.initState(); SharedPreferences.getInstance().then((p) { if (mounted) setState(() => dark = p.getBool('dark') ?? true); }); }
  void changeTheme(bool value) async { final p = await SharedPreferences.getInstance(); await p.setBool('dark', value); if (mounted) setState(() => dark = value); }
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'DövizPro', debugShowCheckedModeBanner: false, themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087F65)), useMaterial3: true),
    darkTheme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: navy, colorScheme: ColorScheme.fromSeed(seedColor: green, brightness: Brightness.dark), useMaterial3: true, appBarTheme: const AppBarTheme(backgroundColor: navy, elevation: 0)),
    home: Dashboard(onTheme: changeTheme, dark: dark),
  );
}

class Dashboard extends StatefulWidget {
  final ValueChanged<bool> onTheme; final bool dark;
  const Dashboard({super.key, required this.onTheme, required this.dark});
  @override State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final api = MarketService(); final amount = TextEditingController(text: '100');
  Map<String,double> rates = {}; bool busy = true; String? error; DateTime? updated;
  List<FlSpot> historySpots = []; bool historyBusy = false; String? historyError; int historyDays = 30;
  List<CryptoTicker> cryptoTickers = []; bool cryptoBusy = false; String? cryptoError; DateTime? cryptoUpdated;
  GoldQuote? goldQuote; bool goldBusy = false; String? goldError;
  int tab = 0; String from = 'USD', to = 'TRY'; final assets = <String>[]; final code = TextEditingController(); final qty = TextEditingController();
  Timer? refreshTimer; Timer? cryptoRefreshTimer;
  @override void initState() { super.initState(); load(); loadHistory(); loadCrypto(); loadGold(); refreshTimer = Timer.periodic(const Duration(minutes: 5), (_) { load(silent: true); loadHistory(); });
    cryptoRefreshTimer = Timer.periodic(const Duration(minutes: 1), (_) { if (mounted) { loadCrypto(); loadGold(); } }); SharedPreferences.getInstance().then((p) { if (mounted) setState(() => assets.addAll(p.getStringList('assets') ?? [])); }); }
  @override void dispose() { refreshTimer?.cancel(); cryptoRefreshTimer?.cancel(); amount.dispose(); code.dispose(); qty.dispose(); super.dispose(); }
  Future<void> load({bool silent = false}) async {
    if (!silent && mounted) setState(() { busy = true; error = null; });
    try { final data = await api.fetchRates(); if (!mounted) return; setState(() { rates = data; busy = false; error = null; updated = DateTime.now(); }); }
    catch (e) { if (!mounted) return; setState(() { busy = false; error = e.toString().replaceFirst('Exception: ', ''); }); }
  }
  Future<void> loadGold() async {
    if (goldBusy) return;
    if (mounted) setState(() => goldBusy = true);
    try {
      final data = await api.fetchGoldSpot();
      if (!mounted) return;
      setState(() { goldQuote = data; goldBusy = false; goldError = null; });
    } catch (e) {
      if (!mounted) return;
      setState(() { goldBusy = false; goldError = e.toString().replaceFirst('Exception: ', ''); });
    }
  }
  Future<void> loadCrypto() async {
    if (cryptoBusy) return;
    if (mounted) setState(() => cryptoBusy = true);
    try {
      final data = await api.fetchCryptoTickers();
      if (!mounted) return;
      setState(() {
        cryptoTickers = data;
        cryptoBusy = false;
        cryptoError = null;
        cryptoUpdated = DateTime.now();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        cryptoBusy = false;
        cryptoError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }
  Future<void> loadHistory({int? days}) async {
    if (days != null) historyDays = days;
    if (mounted) setState(() { historyBusy = true; historyError = null; });
    try {
      final values = await api.fetchUsdTryHistory(days: historyDays);
      if (!mounted) return;
      setState(() {
        historySpots = values.asMap().entries
            .map((entry) => FlSpot(entry.key.toDouble(), entry.value))
            .toList();
        historyBusy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        historyBusy = false;
        historyError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }
  double? get converted { final n = double.tryParse(amount.text.replaceAll(',', '.')); if (n == null || rates[from] == null || rates[to] == null) return null; return n * rates[to]! / rates[from]!; }
  Future<void> addAsset() async { final n = double.tryParse(qty.text.replaceAll(',', '.')); final c = code.text.trim().toUpperCase(); if (n == null || n <= 0 || c.isEmpty) return; setState(() => assets.add(c + '  •  ' + n.toStringAsFixed(3))); final p = await SharedPreferences.getInstance(); await p.setStringList('assets', assets); code.clear(); qty.clear(); }
  @override Widget build(BuildContext context) {
    final pages = [home(), converter(), markets(), portfolio(), settings()];
    return Scaffold(appBar: AppBar(title: const Row(children: [Icon(Icons.currency_exchange, color: green), SizedBox(width: 9), Text('DövizPro', style: TextStyle(fontWeight: FontWeight.w800))]), actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))]),
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Ana Sayfa'), NavigationDestination(icon: Icon(Icons.swap_horiz), label: 'Çevirici'), NavigationDestination(icon: Icon(Icons.show_chart), label: 'Piyasalar'), NavigationDestination(icon: Icon(Icons.wallet_outlined), label: 'Portföy'), NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Ayarlar')]),
    );
  }
  Widget home() => RefreshIndicator(onRefresh: load, child: ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF123F43), Color(0xFF17243B)]), borderRadius: BorderRadius.circular(24)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('PİYASANIN NABZI', style: TextStyle(color: green, fontWeight: FontWeight.bold, letterSpacing: 1.4)), SizedBox(height: 12), Text('Finansal dünyayı\ntek ekranda takip et.', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800))])),
    const SizedBox(height: 18), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Öne çıkan kurlar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), TextButton(onPressed: () => setState(() => tab = 2), child: const Text('Tümünü gör'))]),
    if (busy && rates.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
    if (error != null) Padding(padding: const EdgeInsets.all(8), child: Text('Veri alınamadı: ' + error!, style: const TextStyle(color: Colors.orange))),
    if (rates['TRY'] != null) rateTile('USD', 'ABD Doları', rates['TRY']!),
    if (rates['EUR'] != null && rates['TRY'] != null) rateTile('EUR', 'Euro', rates['TRY']! / rates['EUR']!),
    if (rates['GBP'] != null && rates['TRY'] != null) rateTile('GBP', 'İngiliz Sterlini', rates['TRY']! / rates['GBP']!),
    const SizedBox(height: 14), Text(updated == null ? 'Referans kurlar yükleniyor.' : 'Son güncelleme: ' + DateFormat('dd.MM.yyyy HH:mm').format(updated!), style: const TextStyle(color: Colors.grey, fontSize: 11)),
    const SizedBox(height: 14), const Text('Frankfurter / ECB günlük referans kurlarıdır; anlık banka alış-satış fiyatı değildir.', style: TextStyle(color: Colors.grey, fontSize: 11)),
  ]));
  Widget rateTile(String symbol, String name, double value) => Card(child: ListTile(leading: CircleAvatar(backgroundColor: green.withValues(alpha: .15), child: Text(symbol.substring(0, 2), style: const TextStyle(color: green))), title: Text(name), subtitle: Text('1 ' + symbol + ' karşılığı TRY'), trailing: Text(NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 3).format(value), style: const TextStyle(fontWeight: FontWeight.bold))));
  Widget converter() => ListView(padding: const EdgeInsets.all(18), children: [const Text('Döviz çevirici', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)), const SizedBox(height: 18), TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Miktar', border: OutlineInputBorder())), const SizedBox(height: 12), currencySelect(from, (v) => setState(() => from = v!)), Center(child: IconButton.filledTonal(onPressed: () => setState(() { final old = from; from = to; to = old; }), icon: const Icon(Icons.swap_vert))), currencySelect(to, (v) => setState(() => to = v!)), const SizedBox(height: 20), Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('HESAPLANAN TUTAR', style: TextStyle(color: Colors.grey)), const SizedBox(height: 8), Text(converted == null ? 'Kur verisi bekleniyor' : NumberFormat('#,##0.####', 'tr_TR').format(converted), style: const TextStyle(fontSize: 28, color: green, fontWeight: FontWeight.bold)), Text(to)]))), const SizedBox(height: 12), const Text('Hesaplama referans kurla yapılır; banka makasları dahil değildir.', style: TextStyle(color: Colors.grey, fontSize: 11))]);
  Widget currencySelect(String value, ValueChanged<String?> onChanged) => DropdownButtonFormField<String>(value: value, decoration: const InputDecoration(border: OutlineInputBorder()), items: ['USD','EUR','GBP','TRY','CHF','JPY','CAD','AUD'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: onChanged);
  Widget markets() => RefreshIndicator(
    onRefresh: () async { await load(); await loadHistory(); await loadCrypto(); await loadGold(); },
    child: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Piyasalar', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text('Günlük referans kurlar ve $historyDays günlük USD/TRY geçmişi', style: const TextStyle(color: Colors.grey)),
      const SizedBox(height: 16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('USD / TRY geçmişi', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [7, 30, 90, 365].map((days) => ChoiceChip(
            label: Text(days == 365 ? '1 yıl' : '$days gün'),
            selected: historyDays == days,
            onSelected: historyBusy ? null : (_) => loadHistory(days: days),
          )).toList()),
          const SizedBox(height: 14),
          if (historySpots.length > 1) historySummary(),
          if (historyBusy && historySpots.isEmpty)
            const SizedBox(height: 180, child: Center(child: CircularProgressIndicator())),
          if (historyError != null)
            Padding(padding: const EdgeInsets.symmetric(vertical: 18), child: Text(historyError!, style: const TextStyle(color: Colors.orange))),
          if (historySpots.length > 1)
            SizedBox(height: 190, child: LineChart(LineChartData(
              minX: 0,
              maxX: (historySpots.length - 1).toDouble(),
              gridData: const FlGridData(show: true, drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              titlesData: const FlTitlesData(
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 48)),
              ),
              lineBarsData: [LineChartBarData(
                spots: historySpots,
                isCurved: true,
                color: green,
                barWidth: 3,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(show: true, color: green.withValues(alpha: .12)),
              )],
            ))),
          if (!historyBusy && historySpots.length < 2 && historyError == null)
            const Text('Grafik için yeterli geçmiş veri bulunamadı.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          const Text('Kaynak: Frankfurter / ECB günlük referans verileri.', style: TextStyle(color: Colors.grey, fontSize: 10)),
        ],
      ))),
      const SizedBox(height: 12),
      const Text('Döviz kurları', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      ...['TRY','EUR','GBP','CHF','JPY','CAD','AUD'].where((c) => rates[c] != null).map((c) => Card(child: ListTile(title: Text(c), subtitle: Text('1 USD = ' + rates[c]!.toStringAsFixed(4) + ' ' + c), leading: const Icon(Icons.show_chart, color: green)))),
      const SizedBox(height: 16),
      const SizedBox(height: 18),
      const Text('Altın spot fiyatı', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Card(child: ListTile(
        leading: const CircleAvatar(backgroundColor: Color(0xFFFFD166), child: Icon(Icons.monetization_on, color: Color(0xFF5C4300))),
        title: const Text('Has altın • XAU/USD'),
        subtitle: Text(goldQuote == null ? (goldError ?? 'Fiyat yükleniyor...') : 'Ons: ${NumberFormat('#,##0.00', 'en_US').format(goldQuote!.usdPerOunce)} USD • Gram: ${NumberFormat('#,##0.00', 'en_US').format(goldQuote!.usdPerGram)} USD'),
        trailing: goldQuote != null && rates['TRY'] != null
            ? Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('₺${NumberFormat('#,##0.00', 'tr_TR').format(goldQuote!.usdPerGram * rates['TRY']!)}', style: const TextStyle(fontWeight: FontWeight.bold, color: green)),
                const Text('gram karşılığı', style: TextStyle(fontSize: 10, color: Colors.grey)),
              ])
            : (goldBusy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('USD/ons')),
      )),
      if (goldQuote != null)
        Text('Altın son güncelleme: ${DateFormat('HH:mm:ss').format(goldQuote!.updatedAt.toLocal())} • Spot referans, kuyumcu makası dahil değil.', style: const TextStyle(color: Colors.grey, fontSize: 10)),
      const SizedBox(height: 18),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Kripto piyasası', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        TextButton.icon(onPressed: loadCrypto, icon: const Icon(Icons.refresh, size: 16), label: const Text('Yenile')),
      ]),
      if (cryptoError != null)
        Text(cryptoError!, style: const TextStyle(color: Colors.orange, fontSize: 11)),
      if (cryptoBusy && cryptoTickers.isEmpty)
        const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())),
      ...cryptoTickers.map((coin) => Card(child: ListTile(
        dense: true,
        leading: CircleAvatar(backgroundColor: green.withValues(alpha: .14), child: Text(coin.symbol.replaceAll('USDT', '').substring(0, coin.symbol.replaceAll('USDT', '').length > 2 ? 2 : coin.symbol.replaceAll('USDT', '').length), style: const TextStyle(color: green, fontWeight: FontWeight.bold))),
        title: Text(coin.symbol.replaceAll('USDT', '')),
        subtitle: Text('24 saat hacim: ${NumberFormat.compact(locale: 'tr_TR').format(coin.quoteVolume)} USDT'),
        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('\$ ${NumberFormat('#,##0.####', 'en_US').format(coin.price)}', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('${coin.changePercent >= 0 ? '+' : ''}${coin.changePercent.toStringAsFixed(2)}%', style: TextStyle(color: coin.changePercent >= 0 ? green : Colors.redAccent, fontSize: 12)),
        ]),
      ))),
      if (cryptoUpdated != null)
        Text('Kripto son güncelleme: ${DateFormat('HH:mm:ss').format(cryptoUpdated!)} • Her dakika yenilenir', style: const TextStyle(color: Colors.grey, fontSize: 10)),
      const SizedBox(height: 12),
      const Text('Kripto: Binance Spot herkese açık piyasa API. Altın: Gold API spot verisi (USD/ons); gram TRY karşılığı referans USD/TRY ile hesaplanır. BIST verisi için lisanslı sağlayıcı bağlantısı henüz gerekli.', style: TextStyle(color: Colors.grey, fontSize: 11)),
    ]),
  );
  Widget historySummary() {
    final values = historySpots.map((spot) => spot.y).toList();
    final first = values.first;
    final last = values.last;
    final change = first == 0 ? 0.0 : ((last - first) / first) * 100;
    final lowest = values.reduce((a, b) => a < b ? a : b);
    final highest = values.reduce((a, b) => a > b ? a : b);
    final changeColor = change >= 0 ? green : Colors.redAccent;
    final number = NumberFormat('#,##0.0000', 'tr_TR');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('DÖNEM ÖZETİ', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Değişim', style: TextStyle(color: Colors.grey, fontSize: 11)),
                  const SizedBox(height: 4),
                  Text('${change >= 0 ? '+' : ''}${change.toStringAsFixed(2)}%',
                    style: TextStyle(color: changeColor, fontSize: 19, fontWeight: FontWeight.bold)),
                ])),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('En düşük', style: TextStyle(color: Colors.grey, fontSize: 11)),
                  const SizedBox(height: 4),
                  Text('₺${number.format(lowest)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                ])),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('En yüksek', style: TextStyle(color: Colors.grey, fontSize: 11)),
                  const SizedBox(height: 4),
                  Text('₺${number.format(highest)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                ])),
              ],
            ),
          ],
        ),
      ),
    );
  }
  double? assetValueTry(String entry) {
    final parts = entry.split('  •  ');
    if (parts.length != 2) return null;
    final symbol = parts.first.trim().toUpperCase();
    final quantity = double.tryParse(parts.last.trim());
    if (quantity == null) return null;
    if (symbol == 'XAU') {
      final usdTry = rates['TRY'];
      return goldQuote == null || usdTry == null ? null : quantity * goldQuote!.usdPerGram * usdTry;
    }
    if (rates.containsKey(symbol) && rates['TRY'] != null) {
      final currencyRate = symbol == 'USD' ? 1.0 : rates[symbol]!;
      if (currencyRate == 0) return null;
      return quantity * rates['TRY']! / currencyRate;
    }
    final matches = cryptoTickers.where((item) => item.symbol == '${symbol}USDT');
    if (matches.isNotEmpty && rates['TRY'] != null) {
      return quantity * matches.first.price * rates['TRY']!;
    }
    return null;
  }
  Widget portfolio() {
    final values = assets.map(assetValueTry).toList();
    final priced = values.whereType<double>().toList();
    final total = priced.fold<double>(0, (sum, value) => sum + value);
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Portföyüm', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('TAHMİNİ PORTFÖY DEĞERİ', style: TextStyle(color: Colors.grey, fontSize: 11, letterSpacing: 1)),
        const SizedBox(height: 6),
        Text(priced.isEmpty ? 'Fiyat verisi bekleniyor' : NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 2).format(total), style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: green)),
        Text('${priced.length}/${assets.length} varlık fiyatlandırılabildi • Canlı/referans fiyatlarla yaklaşık değer', style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ]))),
      const SizedBox(height: 12),
      TextField(controller: code, decoration: const InputDecoration(labelText: 'Varlık kodu (USD, EUR, XAU gramı, BTC vb.)', border: OutlineInputBorder())),
      const SizedBox(height: 10),
      TextField(controller: qty, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Miktar', border: OutlineInputBorder())),
      const SizedBox(height: 10),
      FilledButton.icon(onPressed: addAsset, icon: const Icon(Icons.add), label: const Text('Portföye ekle')),
      const SizedBox(height: 14),
      if (assets.isEmpty) const Text('Henüz varlık eklenmedi.', style: TextStyle(color: Colors.grey)),
      ...assets.asMap().entries.map((e) {
        final value = assetValueTry(e.value);
        return Card(child: ListTile(
          title: Text(e.value),
          subtitle: Text(value == null ? 'Fiyat verisi bulunamadı' : NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 2).format(value)),
          trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async {
            setState(() => assets.removeAt(e.key));
            final p = await SharedPreferences.getInstance();
            await p.setStringList('assets', assets);
          }),
        ));
      }),
      const SizedBox(height: 10),
      const Text('Desteklenen değerleme: döviz kodları, XAU (gram) ve listelenen USDT kripto paraları. BIST varlıkları fiyat bağlantısı olmadığı için toplam değere dahil edilmez. Alış maliyeti tutulmadığından kâr/zarar hesaplanmaz.', style: TextStyle(color: Colors.grey, fontSize: 11)),
    ]);
  }
  Widget settings() => ListView(padding: const EdgeInsets.all(18), children: [const Text('Ayarlar', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)), SwitchListTile(title: const Text('Koyu tema'), value: widget.dark, onChanged: widget.onTheme), const Divider(), const ListTile(leading: Icon(Icons.info_outline), title: Text('DövizPro'), subtitle: Text('Sürüm 1.0.0 • Android ve iOS')), const Padding(padding: EdgeInsets.all(8), child: Text('Veri kaynağı Frankfurter API / ECB referans kurlarıdır. Altın, BIST ve kripto için lisanslı veri entegrasyonu gerekir. Uygulama yatırım tavsiyesi vermez.', style: TextStyle(color: Colors.grey, fontSize: 11)))]);
}
