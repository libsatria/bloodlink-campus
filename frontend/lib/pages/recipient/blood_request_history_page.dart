
import 'package:flutter/material.dart';

import '../../services/blood_request_service.dart';
import 'blood_request_detail_page.dart';

class BloodRequestHistoryPage extends StatefulWidget {
  const BloodRequestHistoryPage({super.key});

  @override
  State<BloodRequestHistoryPage> createState() =>
      _BloodRequestHistoryPageState();
}

class _BloodRequestHistoryPageState
    extends State<BloodRequestHistoryPage> {
  static const Color primaryColor = Color(0xFF9F1D35);
  static const Color backgroundColor = Color(0xFFF8F8FA);

  final BloodRequestService _service = BloodRequestService();

  late Future<List<Map<String, dynamic>>> _requestsFuture;

  @override
  void initState() {
    super.initState();
    _requestsFuture = _service.getBloodRequests();
  }

  void _loadRequests() {
    setState(() {
      _requestsFuture = _service.getBloodRequests();
    });
  }

  Future<void> _openRequestDetail(String id) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => BloodRequestDetailPage(
          requestId: id,
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      _loadRequests();
    }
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

  Widget _buildRequestCard(Map<String, dynamic> request) {
    final id = request['id']?.toString() ?? '';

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

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: id.isEmpty ? null : () => _openRequestDetail(id),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.bloodtype,
                    color: primaryColor,
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Golongan $golongan$rhesus',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF292929),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _statusLabel(status),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),

              _buildInfoRow(
                Icons.water_drop_outlined,
                'Jumlah kebutuhan',
                '$jumlah unit',
              ),
              const SizedBox(height: 12),

              _buildInfoRow(
                Icons.location_on_outlined,
                'Lokasi',
                lokasi,
              ),
              const SizedBox(height: 12),

              _buildInfoRow(
                Icons.calendar_today_outlined,
                'Tanggal pengajuan',
                tanggal,
              ),

              if (catatan != null && catatan.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.notes,
                  'Catatan',
                  catatan,
                ),
              ],

              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat detail',
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: primaryColor,
                      size: 13,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Colors.black54,
          size: 19,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF292929),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 72,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum Ada Permintaan Darah',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Permintaan darah yang kamu ajukan '
              'akan ditampilkan di halaman ini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Riwayat',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadRequests,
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
          'Riwayat Permintaan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadRequests,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _requestsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          if (snapshot.hasError) {
            return _buildErrorState(
              snapshot.error
                  .toString()
                  .replaceFirst('Exception: ', ''),
            );
          }

          final requests = snapshot.data ?? [];

          if (requests.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            color: primaryColor,
            onRefresh: () async {
              final future = _service.getBloodRequests();

              setState(() {
                _requestsFuture = future;
              });

              await future;
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  '${requests.length} Permintaan Darah',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF292929),
                  ),
                ),
                const SizedBox(height: 16),
                ...requests.map(_buildRequestCard),
              ],
            ),
          );
        },
      ),
    );
  }
}
