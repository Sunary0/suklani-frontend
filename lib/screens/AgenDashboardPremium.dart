import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../services/agen_service.dart';

class AgenDashboardPremium extends StatefulWidget {
  const AgenDashboardPremium({super.key});

  @override
  _AgenDashboardPremiumState createState() => _AgenDashboardPremiumState();
}

class _AgenDashboardPremiumState extends State<AgenDashboardPremium>
    with TickerProviderStateMixin {
  Map<String, dynamic>? dashboard;
  bool loading = true;

  late final AnimationController _controller;
  late final Animation<double> _animation;
  late final TooltipBehavior _tooltipBehavior;

  final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _tooltipBehavior = TooltipBehavior(enable: true);
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    loadData();
  }

  Future<void> loadData() async {
    setState(() => loading = true);
    final data = await AgenService.getDashboardPremium();
    if (!mounted) return;

    if (data.containsKey("error") && data["error"] == true) {
      setState(() {
        dashboard = null;
        loading = false;
      });
      return;
    }

    setState(() {
      dashboard = data;
      loading = false;
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return _loadingScreen();

    if (dashboard == null) {
      return Scaffold(
        appBar: _gradientAppBar("Dashboard Agen Premium"),
        body: const Center(
          child: Text("Data dashboard tidak tersedia / Agen ID belum terdaftar"),
        ),
      );
    }

    final stats = dashboard!;
    return Scaffold(
      appBar: _gradientAppBar("Dashboard Agen Premium"),
      body: RefreshIndicator(
        onRefresh: loadData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: _animatedStatCard("Jamaah", stats["total_jamaah"] ?? 0, Icons.group, Colors.orange)),
                  const SizedBox(width: 12),
                  Expanded(child: _animatedStatCard("Transaksi", stats["total_transaksi"] ?? 0, Icons.payment, Colors.green)),
                ],
              ),
              const SizedBox(height: 12),
              _animatedStatCard("Total Nominal", stats["total_nominal"] ?? 0, Icons.monetization_on, Colors.purple, isCurrency: true),
              const SizedBox(height: 20),
              if (stats["chart_jamaah"] != null)
                ExpansionTile(
                  title: const Text("Jamaah per Bulan", style: TextStyle(fontWeight: FontWeight.bold)),
                  children: [_chartContainer(_lineChart(stats["chart_jamaah"], Colors.orange))],
                ),
              if (stats["chart_transaksi"] != null)
                ExpansionTile(
                  title: const Text("Transaksi per Bulan", style: TextStyle(fontWeight: FontWeight.bold)),
                  children: [_chartContainer(_barChart(stats["chart_transaksi"], Colors.green))],
                ),
              if (stats["chart_status"] != null)
                ExpansionTile(
                  title: const Text("Distribusi Status Pembayaran", style: TextStyle(fontWeight: FontWeight.bold)),
                  children: [_chartContainer(_pieChart(stats["chart_status"]))],
                ),
              const SizedBox(height: 20),
              const Text("Transaksi Terbaru", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ...(stats["recent_transactions"] as List? ?? []).map((t) {
                Color badgeColor = t["status"] == "Lunas" ? Colors.green : Colors.orange;
                return _transactionCard(
                  t["nama_jamaah"] ?? "-",
                  t["tanggal"] ?? "-",
                  t["jumlah"] ?? 0,
                  t["status"] ?? "-",
                  badgeColor,
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  // ==== WIDGETS ====
  Widget _loadingScreen() => Scaffold(
        appBar: _gradientAppBar("Dashboard Agen Premium"),
        body: const Center(child: CircularProgressIndicator()),
      );

  PreferredSizeWidget _gradientAppBar(String title) => AppBar(
        title: Text(title),
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade700, Colors.blue.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      );

  Widget _animatedStatCard(String title, dynamic value, IconData icon, Color color, {bool isCurrency = false}) => ScaleTransition(
        scale: _animation,
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(icon, size: 40, color: color),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TweenAnimationBuilder(
                      tween: IntTween(begin: 0, end: value is int ? value : int.tryParse(value.toString()) ?? 0),
                      duration: const Duration(milliseconds: 800),
                      builder: (context, dynamic val, child) => Text(
                        isCurrency ? currencyFormatter.format(val) : val.toString(),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

  Widget _chartContainer(Widget chart) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
        ),
        child: SizedBox(height: 220, child: chart),
      );

  Widget _lineChart(List<dynamic> data, Color color) => SfCartesianChart(
        tooltipBehavior: _tooltipBehavior,
        primaryXAxis: CategoryAxis(),
        series: [
          LineSeries<Map<String, dynamic>, String>(
            dataSource: data.cast<Map<String, dynamic>>(),
            xValueMapper: (d, _) => d["bulan"] ?? "-",
            yValueMapper: (d, _) => d["jumlah"] ?? 0,
            markerSettings: const MarkerSettings(isVisible: true),
            width: 4,
            color: color,
            animationDuration: 800,
          )
        ],
      );

  Widget _barChart(List<dynamic> data, Color color) => SfCartesianChart(
        tooltipBehavior: _tooltipBehavior,
        primaryXAxis: CategoryAxis(),
        series: [
          ColumnSeries<Map<String, dynamic>, String>(
            dataSource: data.cast<Map<String, dynamic>>(),
            xValueMapper: (d, _) => d["bulan"] ?? "-",
            yValueMapper: (d, _) => d["jumlah"] ?? 0,
            color: color,
            animationDuration: 800,
          )
        ],
      );

  Widget _pieChart(List<dynamic> data) => SfCircularChart(
        legend: Legend(isVisible: true),
        tooltipBehavior: _tooltipBehavior,
        series: [
          PieSeries<Map<String, dynamic>, String>(
            dataSource: data.cast<Map<String, dynamic>>(),
            xValueMapper: (d, _) => d["status"] ?? "-",
            yValueMapper: (d, _) => d["jumlah"] ?? 0,
            dataLabelSettings: const DataLabelSettings(isVisible: true),
            animationDuration: 800,
          )
        ],
      );

  Widget _transactionCard(String name, String date, dynamic amount, String status, Color color) => Card(
        elevation: 3,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: const Icon(Icons.receipt_long, color: Colors.blue),
          title: Text(name),
          subtitle: Text(date),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(currencyFormatter.format(amount), style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      );
}
