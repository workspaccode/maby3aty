import 'package:fluent_ui/fluent_ui.dart';
import 'package:fluent_ui/fluent_ui.dart' as ui;

import '../../../core/theme/app_theme.dart';
import 'sales_reports_screen.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: const PageHeader(title: Text('التقارير')),
      content: Padding(
        padding: const EdgeInsets.all(AppTheme.paddingMedium),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: AppTheme.paddingMedium,
          crossAxisSpacing: AppTheme.paddingMedium,
          childAspectRatio: 1.5,
          children: [
            _ReportCard(
              title: 'تقارير المبيعات',
              icon: FluentIcons.chart,
              color: AppTheme.primaryLight,
              onTap: () {
                Navigator.push(
                  context,
                  FluentPageRoute(
                    builder: (context) => const SalesReportsScreen(),
                  ),
                );
              },
            ),
            _ReportCard(
              title: 'تقارير الأرباح',
              icon: FluentIcons.money,
              color: AppTheme.successLight,
              onTap: () {
                // TODO: Implement profit reports
              },
            ),
            _ReportCard(
              title: 'تقارير المخزون',
              icon: FluentIcons.package,
              color: AppTheme.accentLight,
              onTap: () {
                // TODO: Implement inventory reports
              },
            ),
            _ReportCard(
              title: 'تقارير العملاء',
              icon: FluentIcons.people,
              color: AppTheme.warningLight,
              onTap: () {
                // TODO: Implement customer reports
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ReportCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ui.GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.paddingLarge),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 16),
              Text(
                title,
                style: AppTheme.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
