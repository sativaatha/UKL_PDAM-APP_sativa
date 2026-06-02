// lib/controllers/tagihan_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdam_app/models/tagihan_model.dart';
import 'package:pdam_app/models/customer_model.dart';
import 'package:pdam_app/services/tagihan_service.dart';
import 'package:pdam_app/services/customer_service.dart';

class TagihanController extends GetxController {
  final TagihanService _tagihanService = TagihanService();
  final CustomerService _customerService = CustomerService();

  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final tagihans = <TagihanModel>[].obs;
  final customers = <CustomerModel>[].obs;

  // Form controllers
  final customerIdSelected = Rx<int?>(null);
  final monthController = TextEditingController();
  final yearController = TextEditingController();
  final measurementController = TextEditingController();
  final usageController = TextEditingController();

  // Search
  final searchQuery = ''.obs;

  List<TagihanModel> get filteredTagihans {
    if (searchQuery.value.isEmpty) return tagihans;
    final q = searchQuery.value.toLowerCase();
    return tagihans.where((t) {
      final name = (t.customer?.name ?? '').toLowerCase();
      final custNum = (t.customer?.customerNumber ?? '').toLowerCase();
      return name.contains(q) || custNum.contains(q);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadTagihan();
    loadCustomers();
  }

  Future<void> loadTagihan() async {
    isLoading.value = true;
    try {
      tagihans.value = await _tagihanService.getTagihan();
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCustomers() async {
    try {
      customers.value = await _customerService.getCustomers();
    } catch (_) {}
  }

  Future<void> refreshData() async {
    await loadTagihan();
  }

  void showTambahDialog() {
    _clearForm();
    _showFormDialog(isEdit: false);
  }

  void showEditDialog(TagihanModel tagihan) {
    customerIdSelected.value = tagihan.customerId;
    monthController.text = tagihan.month.toString();
    yearController.text = tagihan.year.toString();
    measurementController.text = tagihan.measurementNumber;
    usageController.text = tagihan.usageValue.toString();
    _showFormDialog(isEdit: true, tagihan: tagihan);
  }

  void _clearForm() {
    customerIdSelected.value = null;
    monthController.clear();
    yearController.clear();
    measurementController.clear();
    usageController.clear();
  }

  void _showFormDialog({required bool isEdit, TagihanModel? tagihan}) {
    // Pastikan customers sudah ter-load sebelum buka dialog
    if (customers.isEmpty) {
      loadCustomers();
    }

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Obx(() => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEdit ? 'Edit Tagihan' : 'Tambah Tagihan',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),

                  // Customer dropdown (only on create)
                  if (!isEdit) ...[
                    const Text('Customer',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    customers.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Center(
                                child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2))),
                          )
                        : DropdownButtonFormField<int>(
                            value: customerIdSelected.value,
                            decoration: _inputDecoration('Pilih Customer'),
                            isExpanded: true,
                            items: customers.map((c) {
                              return DropdownMenuItem<int>(
                                value: c.id,
                                child: Text(
                                  '${c.name} - ${c.customerNumber}',
                                  style: const TextStyle(fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (v) => customerIdSelected.value = v,
                          ),
                    const SizedBox(height: 12),
                  ],

                  // Month & Year row
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Bulan',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: monthController,
                              keyboardType: TextInputType.number,
                              decoration: _inputDecoration('1-12'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Tahun',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: yearController,
                              keyboardType: TextInputType.number,
                              decoration: _inputDecoration('2024'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  const Text('No. Meteran',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: measurementController,
                    decoration: _inputDecoration('Nomor Meteran'),
                  ),
                  const SizedBox(height: 12),

                  const Text('Penggunaan (m³)',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: usageController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration('Nilai penggunaan'),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Get.back(),
                          style: OutlinedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isSubmitting.value
                              ? null
                              : () => isEdit
                                  ? _submitEdit(tagihan!)
                                  : _submitCreate(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E3A8A),
                            padding:
                                const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: isSubmitting.value
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : Text(isEdit ? 'Simpan' : 'Tambah',
                                  style: const TextStyle(
                                      color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ],
              )),
        ),
      ),
    );
  }

  Future<void> _submitCreate() async {
    if (customerIdSelected.value == null ||
        monthController.text.isEmpty ||
        yearController.text.isEmpty ||
        measurementController.text.isEmpty ||
        usageController.text.isEmpty) {
      Get.snackbar('Peringatan', 'Semua field harus diisi',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
      return;
    }
    isSubmitting.value = true;
    try {
      await _tagihanService.createTagihan(
        customerId: customerIdSelected.value!,
        month: int.parse(monthController.text),
        year: int.parse(yearController.text),
        measurementNumber: measurementController.text.trim(),
        usageValue: int.parse(usageController.text),
      );
      Get.back();
      Get.snackbar('Berhasil', 'Tagihan berhasil ditambahkan',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
      await loadTagihan();
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> _submitEdit(TagihanModel tagihan) async {
    if (monthController.text.isEmpty ||
        yearController.text.isEmpty ||
        measurementController.text.isEmpty ||
        usageController.text.isEmpty) {
      Get.snackbar('Peringatan', 'Semua field harus diisi',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
      return;
    }
    isSubmitting.value = true;
    try {
      await _tagihanService.updateTagihan(
        tagihan.id,
        month: int.parse(monthController.text),
        year: int.parse(yearController.text),
        measurementNumber: measurementController.text.trim(),
        usageValue: int.parse(usageController.text),
      );
      Get.back();
      Get.snackbar('Berhasil', 'Tagihan berhasil diupdate',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
      await loadTagihan();
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
    } finally {
      isSubmitting.value = false;
    }
  }

  void confirmDelete(TagihanModel tagihan) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.delete_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              const Text('Hapus Tagihan?',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                'Tagihan ${tagihan.customer?.name ?? ''} periode ${tagihan.monthName} ${tagihan.year} akan dihapus.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Get.back();
                        await _doDelete(tagihan.id);
                      },
                      style:
                          ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text('Hapus',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _doDelete(int id) async {
    try {
      await _tagihanService.deleteTagihan(id);
      Get.snackbar('Berhasil', 'Tagihan berhasil dihapus',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
      await loadTagihan();
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
    }
  }

  void confirmVerify(int paymentId, bool accept) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                accept ? Icons.check_circle_outline : Icons.cancel_outlined,
                color: accept ? Colors.green : Colors.red,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                accept ? 'Terima Pembayaran?' : 'Tolak Pembayaran?',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Get.back();
                        try {
                          if (accept) {
                            await _tagihanService.verifyPayment(paymentId);
                          } else {
                            await _tagihanService.rejectPayment(paymentId);
                          }
                          Get.snackbar(
                            'Berhasil',
                            accept
                                ? 'Pembayaran diterima'
                                : 'Pembayaran ditolak',
                            backgroundColor:
                                accept ? Colors.green : Colors.orange,
                            colorText: Colors.white,
                            snackPosition: SnackPosition.TOP,
                          );
                          await loadTagihan();
                        } catch (e) {
                          Get.snackbar('Error', e.toString(),
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                              snackPosition: SnackPosition.TOP);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accept ? Colors.green : Colors.red,
                      ),
                      child: Text(
                        accept ? 'Terima' : 'Tolak',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Colors.black38),
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  @override
  void onClose() {
    monthController.dispose();
    yearController.dispose();
    measurementController.dispose();
    usageController.dispose();
    super.onClose();
  }
}