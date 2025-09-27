import 'package:flutter/material.dart';
import 'form_mahasiswa.dart';
import '/database/db_helper.dart';
import '/model/mahasiswa.dart';

class ListMahasiswaPage extends StatefulWidget {
  const ListMahasiswaPage({Key? key}) : super(key: key);

  @override
  _ListMahasiswaPageState createState() => _ListMahasiswaPageState();
}

class _ListMahasiswaPageState extends State<ListMahasiswaPage> {
  List<Mahasiswa> listMahasiswa = [];
  DbHelper db = DbHelper();

  @override
  void initState() {
    super.initState();
    _getAllMahasiswa();
  }
  // list mhs
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Data Mahasiswa"), 
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
      ),
      body: ListView.builder(
        itemCount: listMahasiswa.length,
        itemBuilder: (context, index) {
          Mahasiswa mhs = listMahasiswa[index];
          return Card(
            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            elevation: 3,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blueAccent,
                child: Text(
                  mhs.nama?[0].toUpperCase() ?? '?',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(
                '${mhs.nama}',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.numbers, size: 16, color: Colors.grey[600]),
                      SizedBox(width: 4),
                      Text('Nomor: ${mhs.nomor}'),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                      SizedBox(width: 4),
                      Expanded(child: Text('${mhs.alamat}')),
                    ],
                  ),
                ],
              ),
              isThreeLine: true,
              trailing: Icon(Icons.more_vert, color: Colors.blueAccent),
              onTap: () {
                _showOptionDialog(mhs, index);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        onPressed: _openFormCreate,
        tooltip: 'Tambah Mahasiswa',
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
  // ambil & tampilin data
  Future<void> _getAllMahasiswa() async {
    var list = await db.getAllMahasiswa();
    setState(() {
      listMahasiswa.clear();
      list!.forEach((mhs) {
        listMahasiswa.add(Mahasiswa.fromMap(mhs));
      });
    });
  }
  // apus
  Future<void> _deleteMahasiswa(Mahasiswa mhs, int index) async {
    await db.deleteMahasiswa(mhs.id!);
    setState(() {
      listMahasiswa.removeAt(index);
    });
    
    // sukses hapus alert
    _showSuccessDialog('Data mahasiswa "${mhs.nama}" berhasil dihapus!');
  }
  // buka form tambah
  Future<void> _openFormCreate() async {
    var result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FormMahasiswa()),
    );
    if (result == 'save') {
      await _getAllMahasiswa();
    }
  }
  // buka form edit
  Future<void> _openFormEdit(Mahasiswa mhs) async {
    var result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FormMahasiswa(mahasiswa: mhs)),
    );
    if (result == 'update') {
      await _getAllMahasiswa();
    }
  }
  // opsi dialog
  void _showOptionDialog(Mahasiswa mhs, int index) {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Pilih Aksi'),
        children: [
          SimpleDialogOption(
            child: Row(
              children: [
                Icon(Icons.visibility, color: Colors.blue),
                SizedBox(width: 8),
                Text('Lihat Detail'),
              ],
            ),
            onPressed: () {
              Navigator.pop(context);
              _showDetailDialog(mhs);
            },
          ),
          SimpleDialogOption(
            child: Row(
              children: [
                Icon(Icons.edit, color: Colors.orange),
                SizedBox(width: 8),
                Text('Update'),
              ],
            ),
            onPressed: () {
              Navigator.pop(context);
              _openFormEdit(mhs);
            },
          ),
          SimpleDialogOption(
            child: Row(
              children: [
                Icon(Icons.delete, color: Colors.red),
                SizedBox(width: 8),
                Text('Delete'),
              ],
            ),
            onPressed: () {
              Navigator.pop(context);
              _confirmDelete(mhs, index);
            },
          ),
        ],
      ),
    );
  }
  // konfirmasi hapus
  void _confirmDelete(Mahasiswa mhs, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text("Hapus Mahasiswa"),
          ],
        ),
        content: Text("Yakin ingin menghapus ${mhs.nama}?"),
        actions: [
          TextButton(
            child: Text("Ya", style: TextStyle(color: Colors.red)),
            onPressed: () {
              _deleteMahasiswa(mhs, index);
              Navigator.pop(context);
            },
          ),
          TextButton(
            child: Text("Tidak"),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
  // detail dialog
  void _showDetailDialog(Mahasiswa mhs) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.person, color: Colors.blueAccent),
            SizedBox(width: 8),
            Text('Detail Mahasiswa'),
          ],
        ),
        content: Container(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow(Icons.numbers, 'Nomor', '${mhs.nomor}'),
              _buildDetailRow(Icons.person, 'Nama', '${mhs.nama}'),
              _buildDetailRow(Icons.calendar_today, 'Tgl Lahir', '${mhs.tlahir}'),
              _buildDetailRow(
                mhs.jkelamin == 'Laki-laki' ? Icons.male : Icons.female, 
                'Jenis Kelamin', 
                '${mhs.jkelamin}',
                iconColor: mhs.jkelamin == 'Laki-laki' ? Colors.blue : Colors.pink,
              ),
              _buildDetailRow(Icons.location_on, 'Alamat', '${mhs.alamat}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: Text("Tutup"),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
  // baris detail utk detail dialog
  Widget _buildDetailRow(IconData icon, String label, String value, {Color? iconColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon, 
            size: 20, 
            color: iconColor ?? Colors.blueAccent,
          ),
          SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
          ),
          SizedBox(width: 8),
          Text(': ', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
  // sukses hapus alert
  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 8),
              Text('Berhasil'),
            ],
          ),
          content: Text(
            message,
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              child: Text(
                'OK',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }
}