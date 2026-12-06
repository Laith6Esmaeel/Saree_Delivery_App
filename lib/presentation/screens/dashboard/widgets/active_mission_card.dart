import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/models/captain_order_model.dart';
import '../../../../logic/order/captain_order_bloc.dart';
import '../../invoice/submit_invoice_screen.dart';

class ActiveMissionCard extends StatelessWidget {
  final CaptainOrderModel order;
  final bool isBusy;

  const ActiveMissionCard({super.key, required this.order, required this.isBusy});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderPink, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // رأس البطاقة
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.softPink,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'مهمة نشطة • #${order.orderNumber}',
                  style: const TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.w900, fontSize: 12.5),
                ),
              ),
              const Spacer(),
              Text(
                order.orderTypeLabel,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // بيانات العميل وزر الاتصال المباشر
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.backgroundLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person_rounded, color: AppTheme.primaryRed),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.customerName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                      Text(
                        '📍 ${order.addressLabel}: ${order.streetDetails}',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (order.customerPhone.isNotEmpty)
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: AppTheme.successGreen),
                    onPressed: () => launchUrl(Uri.parse('tel:${order.customerPhone}')),
                    icon: const Icon(Icons.call_rounded, color: Colors.white, size: 20),
                  ),
              ],
            ),
          ),

          if (order.cashNote != null && order.cashNote!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '💵 ملاحظة الفكة من العميل: ${order.cashNote}',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF92400E)),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // خطوات التنفيذ حسب نوع الطلب (متاجر متعددة أم مهمة خاصة)
          if (order.isCustomErrand)
            _buildCustomErrandSteps(context)
          else
            _buildMultiStoreSteps(context),

          const SizedBox(height: 14),

          // زر كتابة وإرفاق فاتورة مفصلة من الميدان
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.textPrimary,
                side: const BorderSide(color: Color(0xFFCBD5E1)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SubmitInvoiceScreen(order: order)),
                );
              },
              icon: const Icon(Icons.receipt_long_rounded, color: AppTheme.primaryRed),
              label: Text(
                order.invoices.isEmpty
                    ? 'كتابة / إرفاق فاتورة مفصلة للعميل'
                    : 'إضافة فاتورة أخرى (${order.invoices.length} مسجلة)',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ),
          ),

          const Divider(height: 24),

          // المبلغ النهائي المطلوب تحصيله كاش وزر التسليم النهائي
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('الإجمالي المطلوب كاش عند التسليم:', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              Text(
                SareeFormatters.formatSyp(order.totalCashToCollect),
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppTheme.primaryRed),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (order.status == 'ON_THE_WAY')
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successGreen,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: isBusy
                    ? null
                    : () => context.read<CaptainOrderBloc>().add(DeliverOrderAndCollectCashEvent(order.id)),
                icon: const Icon(Icons.payments_rounded),
                label: Text('تأكيد التسليم وتحصيل ${SareeFormatters.formatSyp(order.totalCashToCollect)}'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMultiStoreSteps(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('محطات الاستلام من المتاجر:', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
        const SizedBox(height: 8),
        ...order.subOrders.map((sub) {
          final isPicked = sub.pickupStatus == 'PICKED_UP';
          final isArrived = sub.pickupStatus == 'ARRIVED';

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isPicked ? const Color(0xFFDCFCE7).withOpacity(0.5) : AppTheme.softPink.withOpacity(0.5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isPicked ? AppTheme.successGreen : AppTheme.borderPink),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: isPicked ? AppTheme.successGreen : AppTheme.primaryRed,
                      child: Text(
                        '${sub.pickupSequence}',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(sub.storeName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                    ),
                    Text(
                      SareeFormatters.formatSyp(sub.storeSubtotal),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ],
                ),
                if (sub.items.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  ...sub.items.map(
                    (it) => Text(
                      '• ${it.productName} ×${it.quantity}${it.itemNote != null ? " (${it.itemNote})" : ""}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                if (!isPicked)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isBusy
                          ? null
                          : () {
                              if (!isArrived) {
                                context.read<CaptainOrderBloc>().add(ArriveAtSubOrderEvent(sub.id));
                              } else {
                                context.read<CaptainOrderBloc>().add(PickupFromSubOrderEvent(sub.id));
                              }
                            },
                      child: Text(!isArrived ? '📍 تسجيل الوصول إلى المتجر' : '📦 تم الاستلام من المتجر'),
                    ),
                  )
                else
                  const Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: AppTheme.successGreen, size: 18),
                      SizedBox(width: 6),
                      Text('تم الاستلام بنجاح', style: TextStyle(color: AppTheme.successGreen, fontWeight: FontWeight.w800, fontSize: 12.5)),
                    ],
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCustomErrandSteps(BuildContext context) {
    final isArrived = order.status == 'ARRIVED_AT_STORE';
    final isOnTheWay = order.status == 'ON_THE_WAY';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.softPink.withOpacity(0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderPink),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🛠️ مهمة خاصة: ${order.errandCategory ?? "طلب خاص"}',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppTheme.primaryRed),
          ),
          const SizedBox(height: 6),
          if (order.pickupAddress != null && order.pickupAddress!.isNotEmpty)
            Text('🚩 موقع التنفيذ: ${order.pickupAddress}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          if (order.errandDescription != null)
            Text('📝 التفاصيل: ${order.errandDescription}', style: const TextStyle(fontSize: 13)),
          if (order.requiresCashAdvance)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                '💰 يتطلب شراء/دفع مسبق (اكتب الفاتورة المفصلة بعد الشراء)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.darkRed),
              ),
            ),
          if (order.errandAttachmentUrl != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(order.errandAttachmentUrl!, height: 120, width: double.infinity, fit: BoxFit.cover),
            ),
          ],
          const SizedBox(height: 12),
          if (!isOnTheWay)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isBusy
                    ? null
                    : () {
                        if (!isArrived) {
                          context.read<CaptainOrderBloc>().add(ArriveAtErrandEvent(order.id));
                        } else {
                          context.read<CaptainOrderBloc>().add(CompleteErrandPickupEvent(order.id));
                        }
                      },
                child: Text(!isArrived ? '📍 وصلت إلى موقع التنفيذ' : '✅ أنجزت المهمة / استلمت الغرض'),
              ),
            ),
        ],
      ),
    );
  }
}