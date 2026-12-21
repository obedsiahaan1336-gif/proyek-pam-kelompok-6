import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/hospital.dart';
import '../../services/hospital_repository.dart';

class HospitalLocationScreen extends StatefulWidget {
  final HospitalRepository repository;

  const HospitalLocationScreen({super.key, required this.repository});

  @override
  State<HospitalLocationScreen> createState() => _HospitalLocationScreenState();
}

class _HospitalLocationScreenState extends State<HospitalLocationScreen> {
  late Future<FetchResult<Hospital>> _futureHospital;

  // Koordinat dummy lokasi Pasien (misal di pusat kota Jakarta)
  final double _patientLat = -6.175392;
  final double _patientLng = 106.827153;

  @override
  void initState() {
    super.initState();
    _futureHospital = widget.repository.fetchHospital();
  }

  // Hitung jarak Haversine dalam kilometer
  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295;
    final a = 0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lokasi & Rute Rumah Sakit'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<FetchResult<Hospital>>(
        future: _futureHospital,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final hospital = snapshot.data!.data;
          final double distance = _calculateDistance(
            _patientLat,
            _patientLng,
            hospital.latitude,
            hospital.longitude,
          );

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Banner Peta Visual Fallback
                Container(
                  height: 220,
                  color: Colors.teal.shade100,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.map,
                        size: 140,
                        color: Colors.teal.shade200,
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.location_on,
                              size: 48, color: Colors.red),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [
                                BoxShadow(
                                    color: Colors.black26, blurRadius: 4),
                              ],
                            ),
                            child: Text(
                              hospital.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.teal),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hospital.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.pin_drop,
                              size: 18, color: Colors.grey),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              hospital.address,
                              style: TextStyle(color: Colors.grey.shade800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Card(
                        color: Colors.teal.shade50,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: Colors.teal.shade200),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Colors.teal,
                                child: Icon(Icons.navigation,
                                    color: Colors.white),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Jarak dari Lokasi Anda:',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey),
                                    ),
                                    Text(
                                      '~${distance.toStringAsFixed(1)} KM',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal,
                                      ),
                                    ),
                                    const Text(
                                      'Estimasi perjalanan: ~15 - 25 menit',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Informasi Kontak & Layanan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.phone, color: Colors.teal),
                        title: const Text('Telepon Darurat / Call Center'),
                        subtitle: Text(hospital.phone ?? '021-0000000'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.email, color: Colors.teal),
                        title: const Text('Email Layanan'),
                        subtitle: Text(
                            hospital.email ?? 'info@rs-aman-damai.example.com'),
                      ),
                      ListTile(
                        leading:
                            const Icon(Icons.access_time, color: Colors.teal),
                        title: const Text('Jam Operasional Poliklinik'),
                        subtitle: const Text('Senin - Sabtu: 08.00 - 20.00 WIB'),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.directions),
                          label: const Text('Buka Rute di Google Maps'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Membuka navigasi Google Maps ke koordinat: ${hospital.latitude}, ${hospital.longitude}',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
