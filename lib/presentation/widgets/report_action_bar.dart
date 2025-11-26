import 'package:fluent_ui/fluent_ui.dart';

import '../../../core/theme/app_theme.dart';

/// Modern Action Bar for Reports with Print and Close buttons
class ReportActionBar extends StatelessWidget {
  final VoidCallback? onPrint;
  final VoidCallback? onExport;
  final bool showPrint;
  final bool showExport;

  const ReportActionBar({
    super.key,
    this.onPrint,
    this.onExport,
    this.showPrint = true,
    this.showExport = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.paddingMedium),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            FluentTheme.of(context).accentColor.withOpacity(0.05),
            FluentTheme.of(context).accentColor.withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(
          color: FluentTheme.of(context).accentColor.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          // Print Button
          if (showPrint)
            Expanded(
              child: FilledButton(
                style: ButtonStyle(
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  ),
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.hovered)) {
                      return AppTheme.primaryLight.withOpacity(0.9);
                    }
                    return AppTheme.primaryLight;
                  }),
                ),
                onPressed: onPrint,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(FluentIcons.print, size: 16),
                    SizedBox(width: 8),
                    Text('طباعة التقرير', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),

          // Export Button (optional)
          if (showExport) ...[
            const SizedBox(width: AppTheme.paddingMedium),
            Expanded(
              child: FilledButton(
                style: ButtonStyle(
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  ),
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.hovered)) {
                      return AppTheme.successLight.withOpacity(0.9);
                    }
                    return AppTheme.successLight;
                  }),
                ),
                onPressed: onExport,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(FluentIcons.excel_document, size: 16),
                    SizedBox(width: 8),
                    Text('تصدير Excel', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(width: AppTheme.paddingMedium),

          // Close Button
          Button(
            style: ButtonStyle(
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              ),
            ),
            onPressed: () => Navigator.pop(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(FluentIcons.chrome_close, size: 14),
                SizedBox(width: 8),
                Text('إغلاق', style: TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
