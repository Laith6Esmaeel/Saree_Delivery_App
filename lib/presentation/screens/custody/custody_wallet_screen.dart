import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../logic/duty/captain_duty_bloc.dart';

class CustodyWalletScreen extends StatefulWidget {
  const CustodyWalletScreen({super.key});

  @override
  State<CustodyWalletScreen> createState() => _CustodyWalletScreenState();
}

class _CustodyWalletScreenState extends State<CustodyWalletScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CaptainDutyBloc>().add(FetchCustodySummaryEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('صندوق العهدة النقدية (COD)')),
      body: BlocBuilder<CaptainDutyBloc, CaptainDutyState>(
        builder: (context, state) {
          final summary = state.custodySummary;
          if (state.isLoadingCustody && summary == null) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryRed));
          }
          if (summary == null) {
            return const Center(child: Text('تعذر تحميل بيانات العهدة النقدية'));
          }

          final ratio = (summary.usagePercentage / 100.0).clamp(0.0, 1.0);

          return RefreshIndicator(
            color: AppTheme.primaryRed,
            onRefresh: () async => context.read<CaptainDutyBloc>().add(FetchCustodySummaryEvent()),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                // بطاقة الرصيد وسقف العهدة
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الكاش المحصّل في عهدتك حالياً',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        SareeFormatters.formatSyp(summary.currentCashCustody),
                        style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 10,
                          backgroundColor: Colors.white24,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            summary.usagePercentage >= 80 ? AppTheme.primaryRed : AppTheme.successGreen,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'نسبة الامتلاء: ${summary.usagePercentage.toStringAsFixed(1)}%',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          Text(
                            'السقف الأعلى: ${SareeFormatters.formatSyp(summary.maxCashLimit)}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                const Text(
                  'سجل الحركات المالية والتصفية (غير قابل للتعديل - BR-06)',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),

                if (summary.ledger.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Center(child: Text('لا توجد حركات مالية مسجلة حتى الآن')),
                  )
                else
                  ...summary.ledger.map((item) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: item.isCollection ? AppTheme.softPink : const Color(0xFFDCFCE7),
                            child: Icon(
                              item.isCollection ? Icons.add_card_rounded : Icons.verified_rounded,
                              color: item.isCollection ? AppTheme.primaryRed : AppTheme.successGreen,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.isCollection
                                      ? 'تحصيل كاش طلب #${item.orderNumber ?? ""}'
                                      : 'تصفية للإدارة المالية (${item.receiptNumber ?? ""})',
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                                ),
                                Text(
                                  'الرصيد بعد الحركة: ${SareeFormatters.formatSyp(item.balanceAfter)}',
                                  style: const TextStyle(fontSize: 11.5, color: AppTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${item.signedAmount >= 0 ? "+" : ""}${SareeFormatters.formatSyp(item.signedAmount)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                              color: item.isCollection ? AppTheme.primaryRed : AppTheme.successGreen,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}