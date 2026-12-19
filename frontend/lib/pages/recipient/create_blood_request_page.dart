
import 'package:flutter/material.dart';

import '../../services/blood_request_service.dart';

class CreateBloodRequestPage extends StatefulWidget {
  const CreateBloodRequestPage({super.key});

  @override
  State<CreateBloodRequestPage> createState() =>
      _CreateBloodRequestPageState();
}

class _CreateBloodRequestPageState
    extends State<CreateBloodRequestPage> {
  static const Color primaryColor = Color(0xFF9F1D35);
  static const Color backgroundColor = Color(0xFFF8F8FA);

  final _formKey = GlobalKey<FormState>();

  final _lokasiController = TextEditingController();
  final _jumlahController = TextEditingController();
  final _catatanController = TextEditingController();

  final BloodRequestService _service = BloodRequestService();

  String _golonganDarah = 'A';
  String _rhesus = '+';

  bool _isLoading = false;

  @override
  void dispose() {
    _lokasiController.dispose();
    _jumlahController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _service.createBloodRequest(
        golonganDarah: _golonganDarah,
        rhesus: _rhesus,
        jumlahUnit: int.parse(_jumlahController.text.trim()),
        lokasi: _lokasiController.text,
        catatan: _catatanController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permintaan darah berhasil diajukan.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Ajukan Permintaan Darah',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Formulir Permintaan Darah',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF292929),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Lengkapi informasi kebutuhan darah berikut '
                  'dengan benar.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),

                // Golongan Darah
                _buildLabel('Golongan Darah'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _golonganDarah,
                  decoration: _inputDecoration(
                    hint: 'Pilih golongan darah',
                  ),
                  items: ['A', 'B', 'AB', 'O'].map((value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _golonganDarah = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 20),

                // Rhesus
                _buildLabel('Rhesus'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _rhesus,
                  decoration: _inputDecoration(
                    hint: 'Pilih rhesus',
                  ),
                  items: ['+', '-'].map((value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value == '+' ? 'Positif (+)' : 'Negatif (-)',
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _rhesus = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 20),

                // Jumlah Unit
                _buildLabel('Jumlah Unit Darah'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _jumlahController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration(
                    hint: 'Contoh: 2',
                    suffix: 'Unit',
                  ),
                  validator: (value) {
                    final jumlah = int.tryParse(
                      value?.trim() ?? '',
                    );

                    if (jumlah == null || jumlah <= 0) {
                      return 'Masukkan jumlah unit berupa angka positif.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Lokasi
                _buildLabel('Lokasi Kebutuhan'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _lokasiController,
                  maxLength: 100,
                  decoration: _inputDecoration(
                    hint: 'Masukkan nama rumah sakit atau lokasi',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Lokasi kebutuhan wajib diisi.';
                    }

                    if (value.trim().length > 100) {
                      return 'Lokasi maksimal 100 karakter.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Catatan
                _buildLabel('Catatan Tambahan (Opsional)'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _catatanController,
                  maxLines: 4,
                  decoration: _inputDecoration(
                    hint: 'Tambahkan informasi kebutuhan darah...',
                  ),
                ),
                const SizedBox(height: 28),

                // Tombol Kirim
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitRequest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          primaryColor.withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Kirim Permintaan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF292929),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    String? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      suffixText: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE0E0E0),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE0E0E0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primaryColor,
          width: 1.5,
        ),
      ),
    );
  }
}
