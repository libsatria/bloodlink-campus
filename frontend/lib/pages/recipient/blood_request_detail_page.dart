
import 'package:flutter/material.dart';

import '../../services/blood_request_service.dart';

class BloodRequestDetailPage extends StatefulWidget {
  final String requestId;
  final bool allowCancellation;

  const BloodRequestDetailPage({
    super.key,
    required this.requestId,
    this.allowCancellation = true,
  });

  @override
  State<BloodRequestDetailPage> createState() =>
      _BloodRequestDetailPageState();
}

class _BloodRequestDetailPageState
    extends State<BloodRequestDetailPage> {
  static const Color primaryColor = Color(0xFF9F1D35);
  static const Color backgroundColor = Color(0xFFF8F8FA);

  final BloodRequestService _service = BloodRequestService();

  late Future<Map<String, dynamic>> _requestFuture;

  bool _isCancelling = false;

  @override
  void initState() {
    super.initState();
    _loadRequest();
  }

  void _loadRequest() {
    _requestFuture = _service.getBloodRequestById(
      widget.requestId,
    );
  }

  String _formatDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return value.toString();

    final localDate = date.toLocal();

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final day = localDate.day.toString().padLeft(2, '0');
    final month = months[localDate.month - 1];
    final year = localDate.year;
    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$day $month $year, $hour:$minute';
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return 'Menunggu';
      case 'cancelled':
        return 'Dibatalkan';
      case 'fulfilled':
        return 'Terpenuhi';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      case 'fulfilled':
        return Colors.green;
      default:
        return Colors.blueGrey;
    }
  }

  Future<void> _cancelRequest() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Batalkan Permintaan?'),
          content: const Text(
            'Apakah kamu yakin ingin membatalkan '
            'permintaan darah ini?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Tidak'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya, Batalkan'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isCancelling = true;
    });

    try {
      await _service.cancelBloodRequest(widget.requestId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permintaan darah berhasil dibatalkan.'),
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
          _isCancelling = false;
        });
      }
    }
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.black54,
            size: 21,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF292929),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetail(Map<String, dynamic> request) {
    final golongan =
        request['golongan_darah_dibutuhkan']?.toString() ?? '-';

    final rhesus =
        request['rhesus_dibutuhkan']?.toString() ?? '';

    final jumlah = request['jumlah_unit']?.toString() ?? '-';

    final lokasi = request['lokasi']?.toString() ?? '-';

    final catatan = request['catatan']?.toString();

    final status = request['status']?.toString() ?? '-';

    final tanggal = _formatDate(request['created_at']);

    final statusColor = _statusColor(status);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 1,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Permintaan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.bloodtype,
                          color: primaryColor,
                          size: 64,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$golongan$rhesus',
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _statusLabel(status),
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 32),
                  _buildInfoRow(
                    Icons.water_drop_outlined,
                    'Jumlah kebutuhan',
                    '$jumlah unit',
                  ),
                  _buildInfoRow(
                    Icons.location_on_outlined,
                    'Lokasi kebutuhan',
                    lokasi,
                  ),
                  _buildInfoRow(
                    Icons.calendar_today_outlined,
                    'Tanggal pengajuan',
                    tanggal,
                  ),
                  if (catatan != null && catatan.trim().isNotEmpty)
                    _buildInfoRow(
                      Icons.notes,
                      'Catatan tambahan',
                      catatan,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (widget.allowCancellation &&
              status.toLowerCase() == 'open')
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isCancelling ? null : _cancelRequest,
                icon: _isCancelling
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.cancel_outlined),
                label: Text(
                  _isCancelling
                      ? 'Membatalkan...'
                      : 'Batalkan Permintaan',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Detail',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(_loadRequest);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Detail Permintaan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _requestFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          if (snapshot.hasError) {
            return _buildError(
              snapshot.error
                  .toString()
                  .replaceFirst('Exception: ', ''),
            );
          }

          final request = snapshot.data;

          if (request == null) {
            return _buildError('Data permintaan tidak ditemukan.');
          }

          return _buildDetail(request);
        },
      ),
    );
  }
}
