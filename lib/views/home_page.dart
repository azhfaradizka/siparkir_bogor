import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../controllers/parking_controller.dart';
import 'reservation_form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => 
      Provider.of<ParkingController>(context, listen: false).fetchParkingLocations()
    );
  }

  @override
  Widget build(BuildContext context) {
    final parkingController = Provider.of<ParkingController>(context);
    final locations = parkingController.parkingList;

    return Scaffold(
      backgroundColor: Colors.grey[50], 
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "SiParkir Bogor",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF4DB6AC)),
                  ),
                  const SizedBox(height: 5),
                  const Text("Mau parkir di mana hari ini?", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 15),
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))
                      ],
                      border: Border.all(color: Colors.grey.shade200)
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey),
                        SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: "Cari lokasi...",
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Container(
              height: 180, 
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))
                ],
              ),
              child: ClipRRect( 
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    FlutterMap(
                      options: MapOptions(
                        initialCenter: const LatLng(-6.5971, 106.8060),
                        initialZoom: 13.0,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.siparkir.app',
                        ),
                        MarkerLayer(
                          markers: locations.map((loc) {
                            return Marker(
                              point: const LatLng(-6.5971, 106.8060), 
                              width: 40,
                              height: 40,
                              child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.fullscreen, color: Colors.black54),
                      ),
                    )
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(25, 10, 25, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text("Pilih Lokasi Parkir", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("Filter", style: TextStyle(color: Color(0xFF4DB6AC), fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            Expanded(
              child: locations.isEmpty 
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    itemCount: locations.length,
                    separatorBuilder: (ctx, i) => const SizedBox(height: 15),
                    itemBuilder: (context, index) {
                      final loc = locations[index];
                      return _buildLocationCard(context, loc);
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard(BuildContext context, dynamic loc) {
    bool isAvailable = loc.slotTersedia > 0;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isAvailable ? const Color(0xFFE0F2F1) : const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.local_parking, 
              color: isAvailable ? const Color(0xFF00695C) : const Color(0xFFC62828),
              size: 30
            ),
          ),
          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.namaLokasi, 
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: isAvailable ? Colors.green : Colors.red),
                    const SizedBox(width: 5),
                    Text(
                      isAvailable ? "Tersedia: ${loc.slotTersedia} Slot" : "PENUH",
                      style: TextStyle(
                        fontSize: 12, 
                        color: isAvailable ? Colors.grey[700] : Colors.red
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  "Rp ${loc.hargaPerJam.toInt()} / jam",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4DB6AC)),
                ),
              ],
            ),
          ),

          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context, 
                MaterialPageRoute(
                  builder: (context) => ReservationFormPage(passedLocation: loc)
                )
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4DB6AC),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              minimumSize: const Size(40, 40),
            ),
            child: const Icon(Icons.arrow_forward_ios, size: 16),
          )
        ],
      ),
    );
  }
}