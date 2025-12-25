import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/LocationModel.dart';
import '../widgets/LocationTile.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({Key? key}) : super(key: key);

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<LocationModel> locations = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadLocations();
  }

  Future<void> loadLocations() async {
    setState(() => loading = true);
    final db = DBHelper();
    final data = await db.getAllLocations();
    setState(() {
      locations = data;
      loading = false;
    });
  }

  Future<void> deleteLocation(int id) async {
    final db = DBHelper();
    await db.deleteLocation(id);
    await loadLocations();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data lokasi dihapus')),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Lokasi'),
        content: const Text('Yakin ingin menghapus lokasi ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              deleteLocation(id);
            },
            child: const Text('Hapus', style: TextStyle(color: Color.fromARGB(255, 0, 162, 3))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Daftar Lokasi',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF47A149),
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black87),
            onPressed: loadLocations,
          )
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(
              color: Color(0xFF47A149),
            ))
          : RefreshIndicator(
              color: const Color(0xFF47A149),
              onRefresh: loadLocations,
              child: locations.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.location_off, size: 64, color: Colors.grey),
                          SizedBox(height: 12),
                          Text(
                            'Belum ada lokasi tersimpan',
                            style: TextStyle(color: Colors.black54, fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      itemCount: locations.length,
                      itemBuilder: (context, index) {
                        final loc = locations[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: LocationTile(
                            location: loc,
                            onDelete: () => _confirmDelete(loc.id!),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}