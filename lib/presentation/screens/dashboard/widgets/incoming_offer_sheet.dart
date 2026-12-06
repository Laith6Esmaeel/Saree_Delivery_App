import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/models/captain_order_model.dart';
import '../../../../logic/order/captain_order_bloc.dart';

class IncomingOfferCard extends StatelessWidget {
  final PendingOfferModel offer;
  final int secondsLeft;
  final bool isBusy;

  const IncomingOfferCard({
    super.key,
    required this.offer,
    required this.secondsLeft,
    required this.isBusy,
  });

  @override
  Widget build(BuildContext context) {
    final order = offer.order;
    final progress = (secondsLeft / 45.0).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.primaryRed, width: 2.2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryRed.withOpacity(0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // شريط التنبيه والعداد التنازلي
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.notifications_active_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 5),
                    Text(
                      'طلب جديد وارد!',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.softPink,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '⏱️ $secondsLeft ثانية',
                  style: const TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.w900, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: AppTheme.softPink,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
            ),
          ),
          const SizedBox(height: 14),

          // تفاصيل الطلب والمبلغ النقدي
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('#${order.orderNumber}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              Text(
                order.orderTypeLabel,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (order.isCustomErrand) ...[
            if (order.pickupAddress != null && order.pickupAddress!.isNotEmpty)
              Text('🚩 مكان التنفيذ: ${order.pickupAddress}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            if (order.errandDescription != null)
              Text('📝 المطلوب: ${order.errandDescription}', style: const TextStyle(fontSize: 13)),
          ] else ...[
            ...order.subOrders.map(
              (sub) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '🏪 محطة ${sub.pickupSequence}: ${sub.storeName} (${SareeFormatters.formatSyp(sub.storeSubtotal)})',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],

          const SizedBox(height: 6),
          Text(
            '📍 التسليم للعميل: ${order.addressLabel} - ${order.streetDetails}',
            style: const TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
          ),

          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('أجرة التوصيل:', style: TextStyle(fontSize: 11.5, color: AppTheme.textSecondary)),
                  Text(
                    SareeFormatters.formatSyp(order.sharedDeliveryFee),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppTheme.successGreen),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('المطلوب تحصيله كاش:', style: TextStyle(fontSize: 11.5, color: AppTheme.textSecondary)),
                  Text(
                    SareeFormatters.formatSyp(order.totalCashToCollect),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.primaryRed),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen),
                  onPressed: isBusy
                      ? null
                      : () => context.read<CaptainOrderBloc>().add(AcceptOfferEvent(offer.assignmentId)),
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text('قبول الطلب الآن'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryRed,
                    side: const BorderSide(color: AppTheme.primaryRed),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: isBusy
                      ? null
                      : () => context.read<CaptainOrderBloc>().add(
                            RejectOfferEvent(
                              assignmentId: offer.assignmentId,
                              reason: 'رفض الكابتن من التطبيق',
                            ),
                          ),
                  child: const Text('رفض', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}