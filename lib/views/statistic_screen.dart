import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/shopping_list_viewmodel.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ShoppingListViewModel>();
    final totalBudgets = viewModel.totalTargetPrice;
    final totalSpent = viewModel.totalSpent;
    final budgets = viewModel.categoryBudgets;
    final spent = viewModel.categorySpent;
    final dailyStats = viewModel.dailyStats;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Thống Kê 📊', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildOverviewCard(totalBudgets, totalSpent),
            const SizedBox(height: 16),

            _buildBudgetCard(budgets),
            const SizedBox(height: 16),

            _buildSpentChartCard(budgets, spent),

            _buildDailyStatsCard(dailyStats),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(double totalBudgets, double totalSpent) {
    final double remaining = totalBudgets - totalSpent;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text('TỔNG QUAN NGÂN SÁCH', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildOverviewItem('Dự kiến', totalBudgets, Colors.blue),
                _buildOverviewItem('Đã chi', totalSpent, Colors.red),
                _buildOverviewItem('Còn lại', remaining, remaining >= 0 ? Colors.green : Colors.redAccent),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewItem(String title, double amount, Color color) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 4),
        Text('${amount.toStringAsFixed(0)}đ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildBudgetCard(Map<String, double> budgets) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.flag_circle, color: Colors.blue),
                SizedBox(width: 8),
                Text('Dự kiến theo hạng mục', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 24),
            if (budgets.isEmpty) const Text('Chưa có dữ liệu...', style: TextStyle(color: Colors.grey)),
            ...budgets.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(entry.key, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                    Text('${entry.value.toStringAsFixed(0)}đ', style: const TextStyle(fontSize: 16, color: Colors.blue, fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSpentChartCard(Map<String, double> budgets, Map<String, double> spent) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.monetization_on, color: Colors.red),
                SizedBox(width: 8),
                Text('💸 Thực tế đã chi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 24),

            if (spent.isEmpty)
              const Center(child: Text('Chưa có khoản chi nào được đánh dấu "Đã mua"', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey))),

            ...spent.entries.map((entry) {
              final categoryName = entry.key;
              final amount = entry.value;
              final maxValue = budgets[categoryName] ?? 1;

              final widthFactor = maxValue == 0 ? 0.0 : (amount / maxValue).clamp(0.0, 1.0);
              final isOverBudget = amount > maxValue;

              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(categoryName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(width: 8),

                    Expanded(
                      flex: 5,
                      child: Container(
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: widthFactor,
                          child: Container(
                            decoration: BoxDecoration(
                              color: isOverBudget ? Colors.red : Colors.green,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    Expanded(
                      flex: 3,
                      child: Text(
                        '${amount.toStringAsFixed(0)}đ',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isOverBudget ? Colors.red : Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            })
          ],
        ),
      ),
    );
  }

  Widget _buildDailyStatsCard(Map<String, Map<String, double>> dailyStats) {
    var sortedDates = dailyStats.keys.toList()
      ..sort((a, b) {
        var partsA = a.split('/');
        var partsB = b.split('/');
        var dateA = DateTime(int.parse(partsA[2]), int.parse(partsA[1]), int.parse(partsA[0]));
        var dateB = DateTime(int.parse(partsB[2]), int.parse(partsB[1]), int.parse(partsB[0]));
        return dateB.compareTo(dateA);
      });

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.calendar_month, color: Colors.purple),
                SizedBox(width: 8),
                Text('📅 Biến động theo ngày', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 24),

            if (sortedDates.isEmpty)
              const Center(child: Text('Chưa có dữ liệu...', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey))),

            ...sortedDates.map((date) {
              final added = dailyStats[date]!['added']!;
              final spent = dailyStats[date]!['spent']!;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.purple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(date, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)),
                    ),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Phát sinh dự kiến', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            Text('+ ${added.toStringAsFixed(0)}đ', style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Thực tế rút ví', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            Text('- ${spent.toStringAsFixed(0)}đ', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 24, thickness: 0.5),
                  ],
                ),
              );
            })
          ],
        ),
      ),
    );
  }
}