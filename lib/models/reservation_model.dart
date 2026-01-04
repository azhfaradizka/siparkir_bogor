class ReservationModel {
  final int id;
  final int userId;
  final int lokasiId;
  final String platNomor;
  final String jamMulai;
  final int durasi;
  final String tanggalReservasi;
  final String status;

  ReservationModel({
    required this.id,
    required this.userId,
    required this.lokasiId,
    required this.platNomor,
    required this.jamMulai,
    required this.durasi,
    required this.tanggalReservasi,
    required this.status,
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
      id: json['id'] ?? 0,
      userId: int.tryParse(json['user_id'].toString()) ?? 0,
      lokasiId:
          int.tryParse(json['lokasi_id'].toString()) ?? 0, 
      platNomor: json['plat_nomor'] ?? '',
      jamMulai: json['jam_mulai'] ?? '',
      durasi: int.tryParse(json['durasi'].toString()) ?? 0,
      tanggalReservasi: json['tanggal_reservasi'] ?? '',
      status: json['status'] ?? 'pending',
    );
  }
}