import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../db/db_helper.dart';
import '../models/LocationModel.dart';
import 'HistoryPage.dart';


class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _latitude;
  String? _longitude;
  String? _address;
  bool _loading = false;

  final _secureStorage = const FlutterSecureStorage(); 

  Future<void> _ensureLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Layanan lokasi belum aktif. Aktifkan GPS terlebih dahulu.')),
      );
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Izin lokasi ditolak permanen. Buka pengaturan untuk mengizinkan.'),
        ),
      );
      await Geolocator.openAppSettings();
      return;
    }

    if (permission != LocationPermission.always && permission != LocationPermission.whileInUse) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Izin lokasi diperlukan untuk melanjutkan.')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _ensureLocationPermission();
    });
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _loading = true);
    try {
      await _ensureLocationPermission();

      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);

      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      Placemark place = placemarks.first;
      String fullAddress =
          "${place.street ?? ''}, ${place.locality ?? ''}, ${place.country ?? ''}";

      setState(() {
        _latitude = position.latitude.toStringAsFixed(6);
        _longitude = position.longitude.toStringAsFixed(6);
        _address = fullAddress;
      });
    } catch (e) {
      if (kDebugMode) debugPrint("Error mendapatkan lokasi: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mendapatkan lokasi')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveLocation() async {
    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan ambil lokasi terlebih dahulu')),
      );
      return;
    }

    final db = DBHelper();
    final now = DateTime.now().toIso8601String();

    final key = encrypt.Key.fromUtf8('12345678901234567890123456789012');
    final iv = encrypt.IV.fromUtf8('1234567890123456');
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encryptedLat = encrypter.encrypt(_latitude!, iv: iv);
    final encryptedLong = encrypter.encrypt(_longitude!, iv: iv);
    final encryptedAddr = encrypter.encrypt(_address ?? 'unknown', iv: iv);

    final newLoc = LocationModel(
      latitude: double.parse(_latitude!),
      longitude: double.parse(_longitude!),
      createdAt: now,
      address: _address,
    );

    // Simpan ke DB
    await db.insertLocation(newLoc);

    // menyimpan data terenkripsi ke secure storage
    await _secureStorage.write(
        key: now,
        value: jsonEncode({
          'lat': encryptedLat.base64,
          'long': encryptedLong.base64,
          'addr': encryptedAddr.base64,
        }));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lokasi berhasil disimpan secara aman')),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            children: [
              TextSpan(
                text: 'Mall Apps\n',
                style: TextStyle(color: Colors.black),
              ),
              TextSpan(
                text: 'Location Tracker',
                style: TextStyle(color: Color(0xFF47A149)), // hijau
              ),
            ],
          ),
        ),
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      elevation: 0,
      toolbarHeight: 90,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Card Container
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(
                  top: 5,
                  left: 20,
                  right: 20,
                  bottom: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8F8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    // gambar menjorok keluar
                    Transform.translate(
                      offset: const Offset(0, -40),
                      child: Image.asset(
                        'assets/karakter.png', 
                        height: 250,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 200,
                            width: 150,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(12),
                            ),
                          );
                        },
                      ),
                    ),
          
                    // Text di bawahnya gambar
                    Transform.translate(
                      offset: const Offset(0, -30),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: const TextSpan(
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          children: [
                            TextSpan(
                              text: 'Lacak Lokasi Anda dengan\n',
                              style: TextStyle(color: Colors.black),
                            ),
                            TextSpan(
                              text: 'Akurat dan Aman',
                              style: TextStyle(color: Color(0xFF47A149)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              //2 button berjejer
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _loading ? null : _getCurrentLocation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF47A149),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Lacak Lokasi Anda',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveLocation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF47A149),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Simpan Lokasi Anda',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Location Info Container
              Column(
                children: [
                  _buildLocationBox(
                    'assets/equator.png',
                    'Longitude',
                    _longitude ?? '0.0',
                    Icons.public,
                  ),
                  const SizedBox(height: 12),
                  _buildLocationBox(
                    'assets/angle.png',
                    'Latitude',
                    _latitude ?? '0.0',
                    Icons.explore,
                  ),
                  const SizedBox(height: 12),
                  _buildLocationBox(
                    'assets/location.png',
                    'Address Detail',
                    _address ?? 'Belum ada data',
                    Icons.location_on,
                  ),
                ],
              ),
              const SizedBox(height: 25),

              //  Button bawah
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const HistoryPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF47A149),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Cek Lokasi Tersimpan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationBox(
    String iconPath, String label, String value, IconData fallbackIcon) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFF47A149), width: 1.5),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          iconPath,
          height: 30,
          width: 30,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              fallbackIcon,
              size: 30,
              color: const Color(0xFF47A149),
            );
          },
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                softWrap: true,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

}