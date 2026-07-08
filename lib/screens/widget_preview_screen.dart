import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';
import '../providers/expense_provider.dart';
import '../widgets/glass_card.dart';

class WidgetPreviewScreen extends StatelessWidget {
  const WidgetPreviewScreen({Key? key}) : super(key: key);

  void _addQuickSimulatedTransaction(BuildContext context, String title, double amount, String category) {
    final provider = Provider.of<ExpenseProvider>(context, listen: false);
    final tx = Transaction(
      id: const Uuid().v4(),
      title: title,
      amount: amount,
      date: DateTime.now(),
      category: category,
      type: TransactionType.expense,
      note: 'Added via Quick Access widget shortcut',
    );
    provider.addTransaction(tx);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Simulated Widget: Added $category expense ($title) for ${provider.currency}${amount.toStringAsFixed(0)}'),
        backgroundColor: const Color(0xFF00F2FE),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);
    final currency = provider.currency;
    final double spend = provider.currentMonthExpenses;
    final double budget = provider.monthlyBudget;
    final double remaining = (budget - spend).clamp(0.0, budget);
    final double progress = provider.budgetProgressPercentage;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              const Text(
                'Home Screen Widget',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Configure, simulate, and preview home widget shortcuts',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 28),

              // Sub-title
              const Text(
                'INTERACTIVE WIDGET PREVIEW',
                style: TextStyle(
                  color: Color(0xFF00F2FE),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),

              // Mock Home Screen Wallpaper Background containing the simulated widget
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  image: const DecorationImage(
                    image: NetworkImage('https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=600&auto=format&fit=crop'), // Elegant abstract background
                    fit: BoxFit.cover,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: Center(
                  // The simulated widget container
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 320),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xE60D111E), // Frosted obsidian widget background
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.white10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Widget Title and Category
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF00F2FE), size: 18),
                                SizedBox(width: 6),
                                Text(
                                  'Ledger Go',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white12,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Widget',
                                style: TextStyle(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Stats
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('SPENT', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 9, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 2),
                                Text(
                                  '$currency${spend.toStringAsFixed(0)}',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('REMAINING', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 9, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 2),
                                Text(
                                  '$currency${remaining.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    color: remaining > 0 ? const Color(0xFF00F2FE) : const Color(0xFFFF5E62),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Linear progress indicator
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Stack(
                            children: [
                              Container(height: 6, color: Colors.white10),
                              FractionallySizedBox(
                                widthFactor: progress,
                                child: Container(
                                  height: 6,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: provider.budgetAlertStatus == 2
                                          ? [const Color(0xFFFF5E62), const Color(0xFFFF2E93)]
                                          : [const Color(0xFF00F2FE), const Color(0xFF4FACFE)],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Quick buttons headers
                        const Divider(color: Colors.white10, height: 1),
                        const SizedBox(height: 10),
                        const Text(
                          'QUICK ACTION SHORTCUTS',
                          style: TextStyle(color: Colors.white30, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 8),

                        // Action shortcuts inside widget
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildWidgetShortcutBtn(
                              context: context,
                              label: '+15 Food',
                              icon: Icons.restaurant_rounded,
                              color: const Color(0xFFFF9F43),
                              onTap: () => _addQuickSimulatedTransaction(context, 'Widget Snack', 15.00, 'Food'),
                            ),
                            _buildWidgetShortcutBtn(
                              context: context,
                              label: '+12 Transit',
                              icon: Icons.directions_car_rounded,
                              color: const Color(0xFF54A0FF),
                              onTap: () => _addQuickSimulatedTransaction(context, 'Widget Taxi', 12.00, 'Transport'),
                            ),
                            _buildWidgetShortcutBtn(
                              context: context,
                              label: '+40 Bills',
                              icon: Icons.receipt_long_rounded,
                              color: const Color(0xFF00D2D3),
                              onTap: () => _addQuickSimulatedTransaction(context, 'Widget Bill', 40.00, 'Bills'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Widget sync status card
              const Text(
                'NATIVE SYSTEM WIDGET SUPPORT',
                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
              const SizedBox(height: 12),

              GlassCard(
                borderRadius: 20,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.sync_rounded, color: Color(0xFF38EF7D), size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Background Sync Configured',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Every transaction added inside the app automatically writes updates to System Shared Storage. The Android HomeScreenWidgetProvider accesses this cache in real-time.',
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12, height: 1.5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'How to Add Widget on Android Device:',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    _buildStepRow('1', 'Long-press on your device Home Screen wallpaper.'),
                    _buildStepRow('2', 'Select "Widgets" from the menu option.'),
                    _buildStepRow('3', 'Search for "Expense Tracker" or "Ledger Go".'),
                    _buildStepRow('4', 'Drag the 2x2 widget card onto your screen.'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWidgetShortcutBtn({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withOpacity(0.03)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepRow(String stepNumber, String instructionText) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: Color(0xFF171D30), shape: BoxShape.circle),
            child: Text(
              stepNumber,
              style: const TextStyle(color: Color(0xFF00F2FE), fontSize: 9, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              instructionText,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
