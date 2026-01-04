class ParkingLocationModel {
  final int id;
  final String namaLokasi;
  final String alamat;
  final int totalKapasitas;
  final int slotTersedia;
  final double hargaPerJam;

  ParkingLocationModel({
    required this.id,
    required this.namaLokasi,
    required this.alamat,
    required this.totalKapasitas,
    required this.slotTersedia,
    required this.hargaPerJam,
  });

  factory ParkingLocationModel.fromJson(Map<String, dynamic> json) {
    return ParkingLocationModel(
      id: json['id'] ?? 0,
      namaLokasi: json['nama_lokasi'] ?? 'Tanpa Nama',
      alamat: json['alamat'] ?? '',
      totalKapasitas: json['total_kapasitas'] ?? 0,
      slotTersedia: json['slot_tersedia'] ?? 0,
      hargaPerJam: double.tryParse(json['harga_per_jam'].toString()) ?? 0.0,
    );
  }
}