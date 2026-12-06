import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/captain_order_model.dart';
import '../../../logic/order/captain_order_bloc.dart';

class _InvoiceItemRowControllers {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController qtyCtrl = TextEditingController(text: '1');
  final TextEditingController priceCtrl = TextEditingController();

  void dispose() {
    nameCtrl.dispose();
    qtyCtrl.dispose();
    priceCtrl.dispose();
  }
}

class SubmitInvoiceScreen extends StatefulWidget {
  final CaptainOrderModel order;
  const SubmitInvoiceScreen({super.key, required this.order});

  @override
  State<SubmitInvoiceScreen> createState() => _SubmitInvoiceScreenState();
}

class _SubmitInvoiceScreenState extends State<SubmitInvoiceScreen> {
  final _vendorNameCtrl = TextEditingController();
  final _vendorPhoneCtrl = TextEditingController();
  final List<_InvoiceItemRowControllers> _rows = [_InvoiceItemRowControllers()];
  File? _receiptFile;

  @override
  void dispose() {
    _vendorNameCtrl.dispose();
    _vendorPhoneCtrl.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  double get _itemsTotal {
    double sum = 0;
    for (final r in _rows) {
      final q = int.tryParse(r.qtyCtrl.text.trim()) ?? 1;
      final p = double.tryParse(r.priceCtrl.text.trim()) ?? 0.0;
      sum += q * p;
    }
    return sum;
  }

  Future<void> _pickReceiptImage(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() => _receiptFile = File(picked.path));
    }
  }

  void _submit() {
    if (_vendorNameCtrl.text.trim().isEmpty || _vendorPhoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال اسم مكان الشراء ورقم هاتفه للتدقيق'),
          backgroundColor: AppTheme.primaryRed,
        ),
      );
      return;
    }

    final parsedItems = [];
    for (final r in _rows) {
      final name = r.nameCtrl.text.trim();
      final qty = int.tryParse(r.qtyCtrl.text.trim()) ?? 1;
      final price = double.tryParse(r.priceCtrl.text.trim()) ?? 0.0;
      if (name.isNotEmpty) {
        parsedItems.add({
          'item_name': name,
          'quantity': qty,
          'price': price,
        });
      }
    }

    if (parsedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال غرض واحد على الأقل'), backgroundColor: AppTheme.primaryRed),
      );
      return;
    }

    context.read<CaptainOrderBloc>().add(
          SubmitCaptainInvoiceEvent(
            orderId: widget.order.id,
            vendorName: _vendorNameCtrl.text.trim(),
            vendorPhone: _vendorPhoneCtrl.text.trim(),
            items: parsedItems,
            receiptImage: _receiptFile,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('كتابة فاتورة • #${widget.order.orderNumber}')),
      body: BlocConsumer<CaptainOrderBloc, CaptainOrderState>(
        listener: (context, state) {
          if (state.invoiceSubmittedSuccess) {
            Navigator.pop(context);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.borderPink),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'بيانات مكان الشراء (تظهر للعميل للشفافية)',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppTheme.primaryRed),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _vendorNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'اسم مكان الشراء / الجهة *',
                          hintText: 'مثال: مركز غاز المزة / مخبر الشام',
                          prefixIcon: Icon(Icons.store_rounded, color: AppTheme.primaryRed),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _vendorPhoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'رقم هاتف مكان الشراء *',
                          hintText: '09xxxxxxxx أو 011xxxxxxx',
                          prefixIcon: Icon(Icons.phone_in_talk_rounded, color: AppTheme.primaryRed),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // قائمة الأغراض المشتراة
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('الأغراض والأسعار:', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                          TextButton.icon(
                            onPressed: () => setState(() => _rows.add(_InvoiceItemRowControllers())),
                            icon: const Icon(Icons.add_circle_rounded, color: AppTheme.primaryRed),
                            label: const Text('إضافة غرض', style: TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                      ...List.generate(_rows.length, (idx) {
                        final row = _rows[idx];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.backgroundLight,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: row.nameCtrl,
                                      decoration: const InputDecoration(labelText: 'اسم الغرض / الخدمة *'),
                                    ),
                                  ),
                                  if (_rows.length > 1)
                                    IconButton(
                                      onPressed: () {
                                        setState(() {
                                          row.dispose();
                                          _rows.removeAt(idx);
                                        });
                                      },
                                      icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.primaryRed),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: row.qtyCtrl,
                                      keyboardType: TextInputType.number,
                                      onChanged: (_) => setState(() {}),
                                      decoration: const InputDecoration(labelText: 'الكمية'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    flex: 2,
                                    child: TextField(
                                      controller: row.priceCtrl,
                                      keyboardType: TextInputType.number,
                                      onChanged: (_) => setState(() {}),
                                      decoration: const InputDecoration(labelText: 'السعر الإفرادي (ل.س) *'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // إرفاق صورة الفاتورة الورقية
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickReceiptImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_rounded, color: AppTheme.primaryRed),
                        label: const Text('تصوير الإيصال', style: TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickReceiptImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_rounded, color: AppTheme.primaryRed),
                        label: const Text('من الاستوديو', style: TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
                if (_receiptFile != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(_receiptFile!, height: 130, width: double.infinity, fit: BoxFit.cover),
                    ),
                  ),

                const SizedBox(height: 18),

                // ملخص المبالغ
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.softPink,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('مجموع هذه الفاتورة:', style: TextStyle(fontWeight: FontWeight.w800)),
                          Text(SareeFormatters.formatSyp(_itemsTotal), style: const TextStyle(fontWeight: FontWeight.w900)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('أجرة التوصيل (محددة من العمليات):', style: TextStyle(fontSize: 12)),
                          Text(
                            SareeFormatters.formatSyp(widget.order.sharedDeliveryFee),
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: state.isActionBusy ? null : _submit,
                    child: state.isActionBusy
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('حفظ وإرسال الفاتورة للعميل'),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}