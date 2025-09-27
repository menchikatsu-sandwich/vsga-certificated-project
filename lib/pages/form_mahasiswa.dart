import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../model/mahasiswa.dart';

class FormMahasiswa extends StatefulWidget {
  final Mahasiswa? mahasiswa;

  FormMahasiswa({this.mahasiswa});

  @override
  _FormMahasiswaState createState() => _FormMahasiswaState();
}

class _FormMahasiswaState extends State<FormMahasiswa> {
  DbHelper db = DbHelper();
  final _formKey = GlobalKey<FormState>();

  TextEditingController? nomor;
  TextEditingController? nama;
  TextEditingController? tlahir;
  TextEditingController? jkelamin;
  TextEditingController? alamat;

  @override
  void initState() {
    nomor = TextEditingController(
        text: widget.mahasiswa == null ? '' : widget.mahasiswa!.nomor.toString());
    nama = TextEditingController(
        text: widget.mahasiswa == null ? '' : widget.mahasiswa!.nama);
    tlahir = TextEditingController(
        text: widget.mahasiswa == null ? '' : widget.mahasiswa!.tlahir);
    jkelamin = TextEditingController(
        text: widget.mahasiswa == null ? '' : widget.mahasiswa!.jkelamin);
    alamat = TextEditingController(
        text: widget.mahasiswa == null ? '' : widget.mahasiswa!.alamat);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mahasiswa == null ? 'Tambah Mahasiswa' : 'Edit Mahasiswa'), 
        backgroundColor: Colors.blueAccent,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            inputField('Nomor', nomor!, TextInputType.number, Icons.numbers, true),
            inputField('Nama', nama!, TextInputType.text, Icons.person, true),
            dateField('Tanggal Lahir', tlahir!, Icons.calendar_today, true),
            genderField('Jenis Kelamin', jkelamin!, Icons.people, true),
            inputField('Alamat', alamat!, TextInputType.text, Icons.location_on, true),
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: ElevatedButton(
                child: Text(
                  widget.mahasiswa == null ? 'Tambah' : 'Update',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    upsertMahasiswa();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget inputField(String label, TextEditingController controller, 
                   TextInputType keyboardType, IconData icon, [bool isRequired = false]) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blueAccent),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.blueAccent, width: 2),
          ),
        ),
        validator: isRequired ? (value) {
          if (value == null || value.isEmpty) {
            return '$label tidak boleh kosong';
          }
          if (label == 'Nomor') {
            if (int.tryParse(value) == null) {
              return 'Nomor harus berupa angka';
            }
          }
          return null;
        } : null,
      ),
    );
  }

  Widget dateField(String label, TextEditingController controller, 
                  IconData icon, [bool isRequired = false]) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blueAccent),
          suffixIcon: Icon(Icons.date_range, color: Colors.blueAccent),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.blueAccent, width: 2),
          ),
        ),
        onTap: () async {
          DateTime? pickedDate = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: ColorScheme.light(
                    primary: Colors.blueAccent,
                    onPrimary: Colors.white,
                    onSurface: Colors.black,
                  ),
                ),
                child: child!,
              );
            },
          );
          
          if (pickedDate != null) {
            String formattedDate = "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year}";
            controller.text = formattedDate;
          }
        },
        validator: isRequired ? (value) {
          if (value == null || value.isEmpty) {
            return '$label tidak boleh kosong';
          }
          return null;
        } : null,
      ),
    );
  }

  Widget genderField(String label, TextEditingController controller, 
                    IconData icon, [bool isRequired = false]) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: DropdownButtonFormField<String>(
        value: controller.text.isEmpty ? null : controller.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blueAccent),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.blueAccent, width: 2),
          ),
        ),
        items: ['Laki-laki', 'Perempuan'].map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Row(
              children: [
                Icon(
                  value == 'Laki-laki' ? Icons.male : Icons.female,
                  color: value == 'Laki-laki' ? Colors.blue : Colors.pink,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(value),
              ],
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          controller.text = newValue ?? '';
        },
        validator: isRequired ? (value) {
          if (value == null || value.isEmpty) {
            return '$label tidak boleh kosong';
          }
          return null;
        } : null,
      ),
    );
  }
  // updet mhs
  Future<void> upsertMahasiswa() async {
    try {
      final data = Mahasiswa(
        id: widget.mahasiswa?.id,
        nomor: int.tryParse(nomor!.text) ?? 0,
        nama: nama!.text,
        tlahir: tlahir!.text,
        jkelamin: jkelamin!.text,
        alamat: alamat!.text,
      );

      if (widget.mahasiswa != null) {
        await db.updateMahasiswa(data);
        _showSuccessDialog('Data mahasiswa berhasil diupdate!', 'update');
      } else {
        await db.saveMahasiswa(data);
        _showSuccessDialog('Data mahasiswa berhasil ditambahkan!', 'save');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSuccessDialog(String message, String result) {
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
                Navigator.pop(context, result);
              },
            ),
          ],
        );
      },
    );
  }
}