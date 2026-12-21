import 'package:flutter/material.dart';

import '../format.dart';
import '../models/doctor.dart';
import '../services/hospital_repository.dart';
import 'doctor_detail_screen.dart';

class DoctorListScreen extends StatefulWidget {
  final HospitalRepository repository;

  const DoctorListScreen({super.key, required this.repository});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  late Future<FetchResult<List<Doctor>>> _doctors;
  final _searchController = TextEditingController();
  String _selectedFilter = 'Semua';

  static const Color primaryTeal = Color(0xFF005E53);

  final List<String> _filters = [
    'Semua',
    'Umum',
    'Anak',
    'Penyakit Dalam',
    'Gigi'
  ];

  @override
  void initState() {
    super.initState();
    _doctors = widget.repository.fetchDoctors();
  }

  void _search(String value) {
    setState(() {
      _doctors = widget.repository.fetchDoctors(
        search: value.trim().isEmpty ? null : value.trim(),
      );
    });
  }

  void _filterByCategory(String filter) {
    setState(() {
      _selectedFilter = filter;
      if (filter == 'Semua') {
        _doctors = widget.repository.fetchDoctors();
      } else {
        _doctors = widget.repository.fetchDoctors(search: filter);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF8),
      appBar: AppBar(
        title: const Text('Cari Dokter'),
        backgroundColor: const Color(0xFFF6FAF8),
        foregroundColor: const Color(0xFF181D1B),
      ),
      body: Column(
        children: [
          // Soft-filled Search Input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari nama dokter atau poli',
                prefixIcon:
                    const Icon(Icons.search, color: Color(0xFF3E4946)),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: _search,
            ),
          ),

          // Filter Pills
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = filter == _selectedFilter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(
                      filter,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF3E4946),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: primaryTeal,
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    shape: const StadiumBorder(),
                    onSelected: (_) => _filterByCategory(filter),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Doctor List
          Expanded(
            child: FutureBuilder<FetchResult<List<Doctor>>>(
              future: _doctors,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final result = snapshot.data!;
                final doctors = result.data;

                if (doctors.isEmpty) {
                  return const Center(
                    child: Text('Dokter tidak ditemukan.'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: doctors.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final doctor = doctors[index];
                    return InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DoctorDetailScreen(
                            repository: widget.repository,
                            doctor: doctor,
                          ),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E9E7)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: const Color(0xFFD4F8EF),
                              child: const Icon(
                                Icons.person,
                                color: Color(0xFF003730),
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doctor.name,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF181D1B),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    doctor.specialization ?? 'Poli Umum',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF3E4946),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  formatRupiah(doctor.consultationFee),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: primaryTeal,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Icon(
                                  Icons.chevron_right,
                                  color: Color(0xFF3E4946),
                                  size: 20,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
