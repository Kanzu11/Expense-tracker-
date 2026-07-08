import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';

class BudgetAlertBanner extends StatelessWidget {
  const BudgetAlertBanner({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        final status = provider.budgetAlertStatus;
        if (status == 0) return const SizedBox.shrink();

        final isExceeded = status == 2;
        final double spend = provider.currentMonthExpenses;
        final double budget = provider.monthlyBudget;
        final currency = provider.currency;

        final Color primaryColor = isExceeded ? const Color(0xFFFF5E62) : const Color(0xFFFF9966);
        final Color secondaryColor = isExceeded ? const Color(0xFFFF2E93) : const Color(0xFFFFD200);

        final title = isExceeded ? 'Budget Limit Exceeded' : 'Approaching Budget Limit';
        final message = isExceeded
            ? 'You have exceeded your monthly limit of $currency${budget.toStringAsFixed(0)} by $currency${(spend - budget).toStringAsFixed(2)}!'
            : 'You have used ${(provider.budgetProgressPercentage * 100).toStringAsFixed(0)}% of your monthly $currency${budget.toStringAsFixed(0)} budget.';

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: primaryColor.withOpacity(0.3),
                    width: 1.5,
                  ),
                  gradient: LinearGradient(
                    colors: [
                      primaryColor.withOpacity(0.12),
                      secondaryColor.withOpacity(0.04),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon Container
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isExceeded ? Icons.warning_rounded : Icons.info_outline_rounded,
                        color: primaryColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Text details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: primaryColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            message,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
