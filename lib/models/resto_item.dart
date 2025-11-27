class RestoItem {
  final int id;
  final String nama;
  final String deskripsi;
  final String pictureID;
  final String kota; // Link ke website asli
  final String rating;

  RestoItem({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.pictureID,
    required this.kota,
    required this.rating,
  });

  // Factory method untuk mengubah JSON menjadi Object RestoItem
  factory RestoItem.fromJson(Map<String, dynamic> json) {
    return RestoItem(
      id: json['id'],
      nama: json['name'] ?? 'No Name',
      deskripsi: json['description'] ?? 'No description',
      pictureID: json['pictureId'] ?? '',
      kota: json['city'] ?? '',
      rating: json['rating'] ?? '',
    );
  }
}