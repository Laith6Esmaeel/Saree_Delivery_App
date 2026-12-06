import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../logic/auth/captain_auth_bloc.dart';

class CaptainLoginScreen extends StatefulWidget {
  const CaptainLoginScreen({super.key});

  @override
  State<CaptainLoginScreen> createState() => _CaptainLoginScreenState();
}

class _CaptainLoginScreenState extends State<CaptainLoginScreen> {
  final _phoneController = TextEditingController(text: '0944000001');

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<CaptainAuthBloc, CaptainAuthState>(
        listener: (context, state) {
          if (state is CaptainAuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppTheme.primaryRed),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is CaptainAuthLoading;

          return Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFFFFE4E6), Color(0xFFFFF1F2), Colors.white],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.borderPink),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryRed.withOpacity(0.08),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 74,
                          height: 74,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppTheme.primaryRed, AppTheme.darkRed],
                            ),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Icon(Icons.sports_motorsports_rounded, color: Colors.white, size: 42),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'سريع كابتن • Saree Captain',
                          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: AppTheme.primaryRed),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'تطبيق كباتن التوصيل المعتمدين • سريع ما بضيع',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'رقم موبايل الكابتن المسجل',
                            hintText: '0944000001',
                            prefixIcon: Icon(Icons.phone_android_rounded, color: AppTheme.primaryRed),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // اختصار سريع للاختبار لحسابات الكباتن المبذورة
                        Wrap(
                          spacing: 8,
                          children: [
                            ActionChip(
                              label: const Text('طارق الخطيب', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                              backgroundColor: AppTheme.softPink,
                              onPressed: () => _phoneController.text = '0944000001',
                            ),
                            ActionChip(
                              label: const Text('مهند الشامي', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                              backgroundColor: AppTheme.softPink,
                              onPressed: () => _phoneController.text = '0944000002',
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: isLoading
                                ? null
                                : () {
                                    final phone = _phoneController.text.trim();
                                    if (phone.isEmpty) return;
                                    context.read<CaptainAuthBloc>().add(CaptainPhoneLoginEvent(phone));
                                  },
                            icon: isLoading ? const SizedBox.shrink() : const Icon(Icons.login_rounded),
                            label: isLoading
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                  )
                                : const Text('دخول إلى وردية العمل'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}