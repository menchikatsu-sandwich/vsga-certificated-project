class Mahasiswa {
  int? id;
  int? nomor;
  String? nama;
  String? tlahir;
  String? jkelamin;
  String? alamat;

  Mahasiswa({
    this.id,
    this.nomor,
    this.nama,
    this.tlahir,
    this.jkelamin,
    this.alamat,
  });

  Map<String, dynamic> toMap() {
    var map = <String, dynamic>{};
    if (id != null) {
      map['id'] = id;
    }
    map['nomor'] = nomor;
    map['nama'] = nama;
    map['tlahir'] = tlahir;
    map['jkelamin'] = jkelamin;
    map['alamat'] = alamat;
    return map;
  }

  Mahasiswa.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    nomor = map['nomor'] != null ? int.tryParse(map['nomor'].toString()) : null;
    nama = map['nama'];
    tlahir = map['tlahir'];
    jkelamin = map['jkelamin'];
    alamat = map['alamat'];
  }
}