import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../controllers/reservation_controller.dart';
import '../controllers/parking_controller.dart'; 

class TicketPage extends StatelessWidget {
  const TicketPage({super.key});

  @override
  Widget build(BuildContext context) {
    final reservationController = Provider.of<ReservationController>(context);

    final parkingController = Provider.of<ParkingController>(
      context,
      listen: false,
    );

    final ticket = reservationController.currentReservation;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tiket Saya"),
        automaticallyImplyLeading: false, 
      ),
      body: ticket == null
          ? _buildEmptyState()
          : _buildActiveTicket(
              context,
              ticket,
              reservationController,
              parkingController,
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.confirmation_number_outlined,
            size: 100,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 20),
          const Text(
            "Tidak ada tiket aktif",
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Silakan booking parkir di menu Home",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTicket(
    BuildContext context,
    dynamic ticket,
    ReservationController resController,
    ParkingController parkController,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: const Text(
              "STATUS: AKTIF (PAID)",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 25),

          Card(
            elevation: 8,
            shadowColor: Colors.black26,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  const Text(
                    "E-TICKET PARKIR",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 30, thickness: 1),

                  QrImageView(
                    data: 'TIKET-${ticket.id}-${ticket.platNomor}',
                    version: QrVersions.auto,
                    size: 220,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Scan QR ini di Gerbang Keluar",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),

                  const Divider(height: 30, thickness: 1),

                  _rowDetail("Plat Nomor", ticket.platNomor, isBold: true),
                  _rowDetail(
                    "Lokasi ID",
                    ticket.lokasiId.toString(),
                  ), 
                  _rowDetail(
                    "Jam Masuk",
                    ticket.jamMulai.toString().substring(0, 5),
                  ),
                  _rowDetail("Tanggal", ticket.tanggalReservasi),
                  _rowDetail("Durasi", "${ticket.durasi} Jam"),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton.icon(
              onPressed: resController.isLoading
                  ? null
                  : () async {
                      bool confirm =
                          await showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text("Selesai Parkir?"),
                              content: const Text(
                                "Pastikan Anda sudah keluar. Slot akan dikosongkan & tiket dihapus.",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text(
                                    "Batal",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text(
                                    "Ya, Selesai",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ) ??
                          false;

                      if (confirm) {
                        bool success = await resController.selesaikanParkir(
                          ticket.id,
                        );

                        if (success) {
                          parkController.fetchParkingLocations();

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: Colors.green,
                                content: Text("Parkir Selesai! Terima kasih."),
                              ),
                            );
                          }
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: Colors.red,
                                content: Text(
                                  "Gagal. Cek koneksi atau coba lagi.",
                                ),
                              ),
                            );
                          }
                        }
                      }
                    },
              icon: resController.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: Text(
                resController.isLoading
                    ? "Proses..."
                    : "SELESAI PARKIR (Check Out)",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 5,
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _rowDetail(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 15)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}