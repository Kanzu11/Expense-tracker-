import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../widgets/glass_card.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _isWeeklyView = true;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);
    final currency = provider.currency;

    final weeklyReports = provider.getWeeklyMondayReports();
    final monthlyReports = provider.getMonthlyReports();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title Header
              const Text(
                'Financial Ledgers',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Automated weekly Monday reviews & monthly digests',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),

              // Switch View Button (Weekly vs Monthly)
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
                        onTap: () => setState(() => _isWeeklyView = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _isWeeklyView ? const Color(0xFF0D111E) : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: _isWeeklyView ? Border.all(color: const Color(0x1FFFFFFF)) : null,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Weekly Monday Reports',
                            style: TextStyle(
                              color: _isWeeklyView ? Colors.white : Colors.white60,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isWeeklyView = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !_isWeeklyView ? const Color(0xFF0D111E) : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: !_isWeeklyView ? Border.all(color: const Color(0x1FFFFFFF)) : null,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Monthly Reports',
                            style: TextStyle(
                              color: !_isWeeklyView ? Colors.white : Colors.white60,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Report Cards List
              _isWeeklyView
                  ? _buildWeeklyList(weeklyReports, currency)
                  : _buildMonthlyList(monthlyReports, currency),
            ],
          ),
        ),
      ),
    );
  }

  // --- Build Weekly Report List ---
  Widget _buildWeeklyList(List<Map<String, dynamic>> reports, String currency) {
    if (reports.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 60.0),
        child: Center(
          child: Text('No weekly reports generated yet.', style: TextStyle(color: Colors.white.withOpacity(0.5))),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final report = reports[index];
        final spending = report['spending'] as double;
        final income = report['income'] as double;
        final net = report['net'] as double;
        final topCat = report['topCategory'] as String;
        final topCatAmt = report['topCategoryAmount'] as double;

        // Calculate comparison with previous week (which is the next item in the list, chronologically older)
        String comparisonText = 'First week';
        bool isDecrease = true;
        bool hasComparison = false;
        double diffPct = 0.0;

        if (index + 1 < reports.length) {
          final prevReport = reports[index + 1];
          final prevSpending = prevReport['spending'] as double;
          hasComparison = true;
          if (prevSpending > 0) {
            diffPct = ((spending - prevSpending) / prevSpending) * 100;
            isDecrease = diffPct <= 0;
            comparisonText = "${diffPct.abs().toStringAsFixed(0)}% ${isDecrease ? 'less' : 'more'} than last week";
          } else {
            comparisonText = "New spending started";
          }
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: GlassCard(
            borderRadius: 24,
            padding: const EdgeInsets.all(20),
            borderColor: const Color(0x1AFFFFFF),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (Week description & Monday pill label)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        report['weekName'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7F00FF).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF7F00FF).withOpacity(0.3)),
                      ),
                      child: const Text(
                        'Monday Review',
                        style: TextStyle(
                          color: Color(0xFFE100FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Comparison Badge (Week over Week)
                if (hasComparison)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDecrease ? const Color(0xFF00D2D3).withOpacity(0.1) : const Color(0xFFFF5E62).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isDecrease ? Icons.trending_down_rounded : Icons.trending_up_rounded,
                          color: isDecrease ? const Color(0xFF00D2D3) : const Color(0xFFFF5E62),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          comparisonText,
                          style: TextStyle(
                            color: isDecrease ? const Color(0xFF00D2D3) : const Color(0xFFFF5E62),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Financial Overview
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('INCOME', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('$currency${income.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SPENDING', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('$currency${spending.toStringAsFixed(0)}', style: const TextStyle(color: Color(0xFFFF5E62), fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('NET SAVED', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                            '$currency${net.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: net >= 0 ? const Color(0xFF00F2FE) : const Color(0xFFFF5E62),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),
                const Divider(color: Colors.white10),
                const SizedBox(height: 8),

                // Top Spending Category Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Top Spending Area:',
                      style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                    ),
                    Text(
                      topCat == 'None' ? 'N/A' : "$topCat ($currency${topCatAmt.toStringAsFixed(0)})",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Build Monthly Report List ---
  Widget _buildMonthlyList(List<Map<String, dynamic>> reports, String currency) {
    if (reports.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 60.0),
        child: Center(
          child: Text('No monthly reports generated yet.', style: TextStyle(color: Colors.white.withOpacity(0.5))),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final report = reports[index];
        final spending = report['spending'] as double;
        final income = report['income'] as double;
        final net = report['net'] as double;
        final topCat = report['topCategory'] as String;
        final topCatAmt = report['topCategoryAmount'] as double;

        // Calculate monthly savings rate
        double savingsRate = 0.0;
        if (income > 0) {
          savingsRate = (net / income) * 100;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: GlassCard(
            borderRadius: 24,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (Month details)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatMonthKey(report['monthKey']),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (savingsRate > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00F2FE).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Savings Rate: ${savingsRate.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Color(0xFF00F2FE),
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                // Financial Grid
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('TOTAL INCOME', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('$currency${income.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('TOTAL SPEND', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('$currency${spending.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFFFF5E62), fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                const Divider(color: Colors.white10),
                const SizedBox(height: 12),

                // Top spending details
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Primary Expense Category:',
                      style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                    ),
                    Text(
                      topCat == 'None' ? 'N/A' : "$topCat ($currency${topCatAmt.toStringAsFixed(0)})",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatMonthKey(String key) {
    try {
      final parts = key.split('-');
      final year = parts[0];
      final monthInt = int.parse(parts[1]);
      final months = [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ];
      return "${months[monthInt - 1]} $year";
    } catch (e) {
      return key;
    }
  }
}
