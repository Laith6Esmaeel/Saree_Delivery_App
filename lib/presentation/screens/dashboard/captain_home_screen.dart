import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../logic/auth/captain_auth_bloc.dart';
import '../../../logic/duty/captain_duty_bloc.dart';
import '../../../logic/order/captain_order_bloc.dart';
import 'widgets/active_mission_card.dart';
import 'widgets/incoming_offer_sheet.dart';

class CaptainHomeScreen extends StatelessWidget {
  const CaptainHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<CaptainAuthBloc>().state;
    final user = authState is CaptainAuthenticated ? authState.user : null;

    return Scaffold(
      body: MultiBlocListener(
        listeners: [
          BlocListener<CaptainDutyBloc, CaptainDutyState>(
            listener: (context, state) {
              if (state.feedback != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.feedback!), backgroundColor: AppTheme.successGreen),
                );
              } else if (state.error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.error!), backgroundColor: AppTheme.primaryRed),
                );
              }
            },
          ),
          BlocListener<CaptainOrderBloc, CaptainOrderState>(
            listener: (context, state) {
              if (state.feedback != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.feedback!), backgroundColor: AppTheme.successGreen),
                );
              } else if (state.error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.error!), backgroundColor: AppTheme.primaryRed),
                );
              }
              if (state.orderDeliveredSuccess) {
                context.read<CaptainDutyBloc>().add(FetchCustodySummaryEvent());
              }
            },
          ),
        ],
        child: BlocBuilder<CaptainDutyBloc, CaptainDutyState>(
          builder: (context, dutyState) {
            return BlocBuilder<CaptainOrderBloc, CaptainOrderState>(
              builder: (context, orderState) {
                final custody = dutyState.custodySummary;
                final captainPos = LatLng(dutyState.latitude, dutyState.longitude);

                return RefreshIndicator(
                  color: AppTheme.primaryRed,
                  onRefresh: () async {
                    context.read<CaptainOrderBloc>().add(FetchActiveMissionEvent());
                    context.read<CaptainDutyBloc>().add(FetchCustodySummaryEvent());
                  },
                  child: CustomScrollView(
                    slivers: [
                      // 1. الهيدر الأحمر ومفتاح الاتصال (Online / Offline)
                      SliverToBoxAdapter(
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(20, 50, 20, 22),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [AppTheme.primaryRed, AppTheme.darkRed],
                            ),
                            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(Icons.sports_motorsports_rounded, color: AppTheme.primaryRed, size: 28),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user?.name ?? 'كابتن سريع',
                                          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                                        ),
                                        Text(
                                          'لوحة: ${user?.captainProfile?.vehiclePlate ?? ""} • سريع ما بضيع',
                                          style: const TextStyle(color: Color(0xFFFFE4E6), fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // زر التبديل بين متصل وغير متصل
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: dutyState.isOnline ? AppTheme.successGreen : Colors.white24,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          dutyState.isOnline ? 'متصل' : 'متوقف',
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12.5),
                                        ),
                                        Switch(
                                          value: dutyState.isOnline,
                                          activeColor: Colors.white,
                                          activeTrackColor: Colors.white38,
                                          onChanged: dutyState.isToggling
                                              ? null
                                              : (val) => context.read<CaptainDutyBloc>().add(ToggleOnlineDutyEvent(val)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (custody != null) ...[
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('العهدة النقدية في يدك:', style: TextStyle(color: Colors.white, fontSize: 12.5)),
                                      Text(
                                        '${SareeFormatters.formatSyp(custody.currentCashCustody)} / ${SareeFormatters.formatSyp(custody.maxCashLimit)}',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      // 2. تنبيه سقف العهدة النقدية (BR-02)
                      if (custody != null && (custody.isNearLimit || custody.isBlockedByLimit))
                        SliverToBoxAdapter(
                          child: Container(
                            margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.primaryRed),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded, color: AppTheme.primaryRed, size: 28),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    custody.isBlockedByLimit
                                        ? 'تنبيه (BR-02): بلغت سقف العهدة النقدية المسموح! يرجى مراجعة الإدارة المالية لتصفية الكاش قبل استقبال طلبات جديدة.'
                                        : 'تنبيه: عهدتك النقدية تجاوزت 80% من السقف المسموح. يرجى التصفية قريباً.',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF991B1B)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // 3. محتوى المهام (العرض الوارد 45 ثانية / المهمة النشطة / الخريطة ورادار الانتظار)
                      SliverPadding(
                        padding: const EdgeInsets.all(16),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            if (orderState.pendingOffer != null)
                              IncomingOfferCard(
                                offer: orderState.pendingOffer!,
                                secondsLeft: orderState.offerSecondsLeft,
                                isBusy: orderState.isActionBusy,
                              ),

                            if (orderState.activeOrder != null)
                              ActiveMissionCard(
                                order: orderState.activeOrder!,
                                isBusy: orderState.isActionBusy,
                              )
                            else if (orderState.pendingOffer == null)
                              _buildIdleRadarAndMap(context, dutyState, captainPos),
                          ]),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildIdleRadarAndMap(BuildContext context, CaptainDutyState dutyState, LatLng captainPos) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(
            height: 250,
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(initialCenter: captainPos, initialZoom: 15.0),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.saree.captain',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: captainPos,
                          width: 48,
                          height: 48,
                          child: Container(
                            decoration: const BoxDecoration(color: AppTheme.primaryRed, shape: BoxShape.circle),
                            child: const Icon(Icons.sports_motorsports_rounded, color: Colors.white, size: 28),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                // زر محاكاة التحرك لتسهيل اختبار التتبع الحي على المحاكي
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onPressed: () {
                      context.read<CaptainDutyBloc>().add(
                            SendGpsLocationEvent(
                              latitude: captainPos.latitude + 0.0008,
                              longitude: captainPos.longitude + 0.0008,
                            ),
                          );
                    },
                    icon: const Icon(Icons.navigation_rounded, size: 16),
                    label: const Text('محاكاة تحرك المتور', style: TextStyle(fontSize: 11.5)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              Icon(
                dutyState.isOnline ? Icons.radar_rounded : Icons.power_settings_new_rounded,
                size: 48,
                color: dutyState.isOnline ? AppTheme.successGreen : AppTheme.textSecondary,
              ),
              const SizedBox(height: 10),
              Text(
                dutyState.isOnline
                    ? 'أنت متصل الآن • بانتظار إسناد طلبات جديدة'
                    : 'أنت في وضع التوقف حالياً',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                dutyState.isOnline
                    ? 'سيصلك إشعار فوري مع صوت وتنبيه فور ترشيحك لأي طلب قريب.'
                    : 'فعّل زر "متصل" في الأعلى لبدء استقبال طلبات التوصيل.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}