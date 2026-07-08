import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction.dart';
import '../providers/expense_provider.dart';
import '../widgets/glass_card.dart';

class ChartsScreen extends StatefulWidget {
  const ChartsScreen({Key? key}) : super(key: key);

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  int _activeChartIndex = 0; // 0 = Spending Trend (Line), 1 = Category Distribution (Pie)
  String _timeRange = 'This Month';

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return const Color(0xFFFF9F43);
      case 'bills':
        return const Color(0xFF00D2D3);
      case 'transport':
        return const Color(0xFF54A0FF);
      case 'entertainment':
        return const Color(0xFF5F27CD);
      case 'health':
        return const Color(0xFFFF6B6B);
      case 'shopping':
        return const Color(0xFF10AC84);
      case 'work':
        return const Color(0xFF1DD1A1);
      case 'side hustle':
        return const Color(0xFF00D2D3);
      default:
        return const Color(0xFF8395A7);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);
    final currency = provider.currency;

    // Filter transactions based on time range (This Month or All Time)
    final now = DateTime.now();
    final filteredTxs = provider.transactions.where((tx) {
      if (_timeRange == 'This Month') {
        return tx.date.year == now.year && tx.date.month == now.month;
      }
      return true;
    }).toList();

    // Spending by Category
    final Map<String, double> categoryMap = {};
    double totalExpenseFiltered = 0.0;
    for (var tx in filteredTxs) {
      if (tx.type == TransactionType.expense) {
        categoryMap[tx.category] = (categoryMap[tx.category] ?? 0.0) + tx.amount;
        totalExpenseFiltered += tx.amount;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Screen Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Visual Analytics',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  DropdownButton<String>(
                    value: _timeRange,
                    dropdownColor: const Color(0xFF0D111E),
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.white60),
                    style: const TextStyle(color: Color(0xFF00F2FE), fontWeight: FontWeight.bold),
                    underline: const SizedBox.shrink(),
                    onChanged: (String? val) {
                      if (val != null) {
                        setState(() {
                          _timeRange = val;
                        });
                      }
                    },
                    items: const [
                      DropdownMenuItem(value: 'This Month', child: Text('This Month')),
                      DropdownMenuItem(value: 'All Time', child: Text('All Time')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Custom Switch Button (Line Chart vs Pie Chart)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF171D30),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeChartIndex = 0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _activeChartIndex == 0 ? const Color(0xFF0D111E) : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: _activeChartIndex == 0 ? Border.all(color: const Color(0x1FFFFFFF)) : null,
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.show_chart_rounded, color: _activeChartIndex == 0 ? const Color(0xFF00F2FE) : Colors.white60, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Spend Trend',
                                style: TextStyle(
                                  color: _activeChartIndex == 0 ? Colors.white : Colors.white60,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeChartIndex = 1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _activeChartIndex == 1 ? const Color(0xFF0D111E) : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: _activeChartIndex == 1 ? Border.all(color: const Color(0x1FFFFFFF)) : null,
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.pie_chart_outline_rounded, color: _activeChartIndex == 1 ? const Color(0xFFFF5E62) : Colors.white60, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Categories',
                                style: TextStyle(
                                  color: _activeChartIndex == 1 ? Colors.white : Colors.white60,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // The Visual Graph Container
              GlassCard(
                borderRadius: 28,
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  height: 280,
                  child: _activeChartIndex == 0
                      ? _buildLineChart(filteredTxs, currency)
                      : _buildPieChart(categoryMap, totalExpenseFiltered),
                ),
              ),

              const SizedBox(height: 28),

              // Detailed Breakdowns list
              const Text(
                'Spending Breakdown',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
              const SizedBox(height: 12),

              categoryMap.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(20),
                      alignment: Alignment.center,
                      child: Text('No spending data to display.', style: TextStyle(color: Colors.white.withOpacity(0.5))),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: categoryMap.length,
                      itemBuilder: (context, index) {
                        final catName = categoryMap.keys.elementAt(index);
                        final catAmt = categoryMap[catName]!;
                        final catColor = _getCategoryColor(catName);
                        final percentage = totalExpenseFiltered > 0 ? (catAmt / totalExpenseFiltered) * 100 : 0.0;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF131726),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0x0FFFFFFF)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: catColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(color: catColor.withOpacity(0.4), blurRadius: 6, offset: const Offset(0, 2))
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      catName,
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${percentage.toStringAsFixed(0)}% of total expenses',
                                      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '$currency${catAmt.toStringAsFixed(2)}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Line Chart Generator ---
  Widget _buildLineChart(List<Transaction> txs, String currency) {
    final expenses = txs.where((tx) => tx.type == TransactionType.expense).toList();
    if (expenses.isEmpty) {
      return Center(
        child: Text('No spending trends to plot.', style: TextStyle(color: Colors.white.withOpacity(0.5))),
      );
    }

    // Group expenses by date (last 7 entries / days)
    expenses.sort((a, b) => a.date.compareTo(b.date)); // Sort chronologically
    
    // Map dates to daily spending sums
    final Map<String, double> dailySpendMap = {};
    for (var tx in expenses) {
      final dateStr = "${tx.date.month}/${tx.date.day}";
      dailySpendMap[dateStr] = (dailySpendMap[dateStr] ?? 0.0) + tx.amount;
    }

    final keys = dailySpendMap.keys.toList();
    // Keep at most 7 recent data points to avoid crowding
    final displayKeys = keys.length > 7 ? keys.sublist(keys.length - 7) : keys;

    List<FlSpot> spots = [];
    double maxX = (displayKeys.length - 1).toDouble();
    double maxY = 0;

    for (int i = 0; i < displayKeys.length; i++) {
      final amt = dailySpendMap[displayKeys[i]]!;
      spots.add(FlSpot(i.toDouble(), amt));
      if (amt > maxY) maxY = amt;
    }

    // Add extra padding to maxY for aesthetic spacing
    maxY = maxY > 0 ? maxY * 1.25 : 100.0;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.white.withOpacity(0.04),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), // Hide y values for ultra-clean UI
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (value, meta) {
                int index = value.toInt();
                if (index >= 0 && index < displayKeys.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      displayKeys[index],
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: maxX,
        minY: 0,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            gradient: const LinearGradient(
              colors: [Color(0xFF00F2FE), Color(0xFF4FACFE), Color(0xFF7F00FF)],
            ),
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF00F2FE).withOpacity(0.3),
                  const Color(0xFF7F00FF).withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Pie Chart Generator ---
  Widget _buildPieChart(Map<String, double> categoryMap, double totalExpense) {
    if (categoryMap.isEmpty) {
      return Center(
        child: Text('No spending data categorized.', style: TextStyle(color: Colors.white.withOpacity(0.5))),
      );
    }

    int idx = 0;
    List<PieChartSectionData> sections = categoryMap.entries.map((entry) {
      final percentage = (entry.value / totalExpense) * 100;
      final color = _getCategoryColor(entry.key);
      final isLarge = percentage > 15;
      final showLabel = percentage > 8;

      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: showLabel ? '${percentage.toStringAsFixed(0)}%' : '',
        radius: isLarge ? 55 : 48,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        badgeWidget: null,
      );
    }).toList();

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(touchCallback: (event, touchResponse) {}),
              borderData: FlBorderData(show: false),
              sectionsSpace: 3,
              centerSpaceRadius: 50,
              sections: sections,
            ),
          ),
        ),
        // Custom Legend alongside the pie chart
        Expanded(
          flex: 2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: categoryMap.keys.take(4).map((catName) {
              final color = _getCategoryColor(catName);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        catName,
                        style: const TextStyle(color: Colors.white70, fontSize: 12, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
