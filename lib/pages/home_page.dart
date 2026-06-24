import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final nimController = TextEditingController();
  final namaController = TextEditingController();

  List<Mahasiswa> mahasiswaList = [];

  bool isLoading = true;
  bool isEdit = false;
  int? selectedId;

  @override
  void initState() {
    super.initState();
    getData();
  }

  // get data
  Future<void> getData() async {
    setState(() {
      isLoading = true;
    });

    try {
      mahasiswaList = await ApiService.getMahasiswa();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    setState(() {
      isLoading = false;
    });
  }

  // hapus data
  Future<void> hapusData(int id) async {
    bool success = await ApiService.deleteMahasiswa(id);
    if (success) {
      getData();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil dihapus')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal menghapus data')));
    }
  }

  // tambah data / update data
  Future<void> tambahData() async {
    // validasi, agar data kosong tidak terkirim
    if (nimController.text.isEmpty || namaController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data wajib diisi')));
      return; // hentikan proses input
    }

    // MODE EDIT
    if (isEdit) {
      bool success = await ApiService.updateMahasiswa(
        id: selectedId!,
        nim: nimController.text,
        nama: namaController.text,
      );

      if (success) {
        setState(() {
          isEdit = false;
          selectedId = null;
        });

        nimController.clear();
        namaController.clear();

        getData();

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Data berhasil diupdate')));
      }
      return;
    }

    // MODE TAMBAH DATA
    bool success = await ApiService.tambahMahasiswa(
      nim: nimController.text,
      nama: namaController.text,
    );

    // jika success
    if (success) {
      nimController.clear(); // kosongkan form nim
      namaController.clear(); // kosongkan form nama

      getData(); // reload ambil data agar data yang kita input muncul
      // pesan
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil disimpan')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal menyimpan')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Anugrah Selan")),
      body: RefreshIndicator(
        onRefresh: getData,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // text input nim
              TextField(
                controller: nimController,
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  border: OutlineInputBorder(),
                ), // InputDecoration
              ), // TextField

              const SizedBox(height: 12),

              // text input nma
              TextField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ), // InputDecoration
              ), // TextField
              const SizedBox(height: 12),

              // ini button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: tambahData,
                  child: Text(isEdit ? 'Update' : 'Simpan'),
                ), // ElevatedButton
              ), // SizedBox

              const SizedBox(height: 20),
              // list
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: mahasiswaList.length,
                        itemBuilder: (context, index) {
                          final data = mahasiswaList[index];

                          // tampilan card
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(child: Text('${data.id}')),
                              title: Text(data.nama),
                              subtitle: Text(data.nim),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // EDIT DATA
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        isEdit = true;
                                        selectedId = data.id;
                                        nimController.text = data.nim;
                                        namaController.text = data.nama;
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                  ),
                                  // KONFIRMASI HAPUS
                                  IconButton(
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) {
                                          return AlertDialog(
                                            title: const Text('Hapus Data'),
                                            content: const Text(
                                              'Yakin ingin menghapus data ini?',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                },
                                                child: const Text('Batal'),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                  hapusData(data.id);
                                                },
                                                child: const Text('Hapus'),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ), // ListTile
                          ); // Card
                        },
                      ), // ListView.builder
              ), // Expanded
            ],
          ), // Column
        ), // Padding
      ), // RefreshIndicator
    ); // Scaffold
  }
}