import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/parking_controller.dart';
import '../models/parking_model.dart';
import 'payment_confirmation_page.dart';

const Color kPrimaryColor = Color(0xFF4DB6AC);

class ReservationFormPage extends StatefulWidget {
  final ParkingLocationModel? passedLocation; 

  const ReservationFormPage({super.key, this.passedLocation});

  @override
  State<ReservationFormPage> createState() => _ReservationFormPageState();
}

class _ReservationFormPageState extends State<ReservationFormPage> {
  ParkingLocationModel? _selectedLocation;
  int _duration = 1;
  TimeOfDay _selectedTime = TimeOfDay.now();
  final TextEditingController _platController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.passedLocation != null) {
      _selectedLocation = widget.passedLocation;
    }
  }

  @override
  Widget build(BuildContext context) {
    final parkingController = Provider.of<ParkingController>(context);
    final locations = parkingController.parkingList; 

    double totalTarif = 0;
    if (_selectedLocation != null) {
      totalTarif = _selectedLocation!.hargaPerJam * _duration;
    }

    final now = DateTime.now();
    final String todayDisplay = "${now.day}/${now.month}/${now.year}";
    final String todayApi = "${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Form Reservasi", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.blue),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Tanggal Booking:", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(todayDisplay, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            const Text('Lokasi Parkir:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            
            widget.passedLocation != null 
            ? Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: Colors.grey)
                ),
                child: Text(
                  _selectedLocation!.namaLokasi,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              )
            : DropdownButtonFormField<ParkingLocationModel>(
                value: _selectedLocation,
                hint: const Text("Pilih Lokasi..."),
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: locations.map((loc) {
                  return DropdownMenuItem(
                    value: loc,
                    child: Text(loc.namaLokasi),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedLocation = val),
              ),

            if (_selectedLocation != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _selectedLocation!.slotTersedia > 0 ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Kapasitas: ${_selectedLocation!.totalKapasitas}"),
                    Text(
                      "Tersedia: ${_selectedLocation!.slotTersedia}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _selectedLocation!.slotTersedia > 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),
            const Text('Jam Masuk:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: _selectedTime,
                );
                if (picked != null && picked != _selectedTime) {
                  setState(() => _selectedTime = picked);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}",
                      style: const TextStyle(fontSize: 16),
                    ),
                    const Icon(Icons.access_time, color: kPrimaryColor),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text('Plat Nomor:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _platController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'Contoh: F 1234 ABC',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            const Text('Durasi (Jam):', style: TextStyle(fontWeight: FontWeight.w600)),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle, color: kPrimaryColor),
                  onPressed: () => setState(() {
                    if(_duration > 1) _duration--;
                  }),
                ),
                Text('$_duration Jam', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: kPrimaryColor),
                  onPressed: () => setState(() {
                    if(_duration < 12) _duration++;
                  }),
                ),
              ],
            ),

            const Divider(height: 40),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total Bayar:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("Rp ${totalTarif.toInt()}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimaryColor)),
              ],
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: (_selectedLocation == null || _platController.text.isEmpty || (_selectedLocation?.slotTersedia ?? 0) <= 0) 
                ? null 
                : () {
                  final jamMasukStr = "${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}:00";
                  
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PaymentConfirmationPage(
                        locationName: _selectedLocation!.namaLokasi,
                        area: "Umum", 
                        duration: _duration,
                        total: totalTarif.toInt(),
                        lokasiId: _selectedLocation!.id,
                        platNomor: _platController.text,
                        jamMasuk: jamMasukStr,
                        tanggalBooking: todayApi,
                      ),
                    ),
                  );
                },
              style: ElevatedButton.styleFrom(
                 backgroundColor: kPrimaryColor,
                 foregroundColor: Colors.white,
                 minimumSize: const Size(double.infinity, 50),
                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Lanjut Pembayaran'),
            ),
          ],
        ),
      ),
    );
  }
}