import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/reservation_controller.dart';
import '../controllers/user_controller.dart';
import 'main_page.dart'; 

const Color kPrimaryColor = Color(0xFF4DB6AC);

class PaymentConfirmationPage extends StatelessWidget {
  final String locationName;
  final String area;
  final int duration;
  final int total;
  final int lokasiId;
  final String platNomor;
  final String jamMasuk;
  final String tanggalBooking;

  const PaymentConfirmationPage({
    super.key,
    required this.locationName,
    required this.area,
    required this.duration,
    required this.total,
    required this.lokasiId,
    required this.platNomor,
    required this.jamMasuk,
    required this.tanggalBooking,
  });

  @override
  Widget build(BuildContext context) {
    final reservationController = Provider.of<ReservationController>(context);
    final userController = Provider.of<UserController>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi Pembayaran')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: <Widget>[
            const Icon(Icons.qr_code_scanner, size: 100, color: kPrimaryColor),
            const SizedBox(height: 20),
            const Text(
              'Scan QRIS untuk Bayar',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 40),

            _row('Lokasi', locationName),
            _row('Plat Nomor', platNomor),
            _row('Jam Masuk', jamMasuk.substring(0, 5)),
            _row('Durasi', '$duration Jam'),
            const Divider(),
            _row('Total Bayar', 'Rp $total', isBold: true),

            const Spacer(),

            ElevatedButton(
              onPressed: reservationController.isLoading
                  ? null
                  : () async {
                      final currentUser = userController.currentUser;
                      if (currentUser == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Silakan Login Dulu")),
                        );
                        return;
                      }

                      bool success = await reservationController.buatReservasi(
                        userId: currentUser.id,
                        lokasiId: lokasiId,
                        platNomor: platNomor,
                        durasi: duration,
                        jamMulai: jamMasuk,
                        tanggalReservasi: tanggalBooking,
                      );

                      if (success && context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MainPage(
                              initialIndex: 1,
                            ), 
                          ),
                          (route) => false, 
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Pembayaran Berhasil! Tiket diterbitkan.",
                            ),
                          ),
                        );
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Gagal Booking!")),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: reservationController.isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Bayar & Proses Tiket'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}