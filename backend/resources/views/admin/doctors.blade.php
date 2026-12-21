@extends('admin.layout')

@section('title', 'Kelola Dokter')
@section('page-header', 'Kelola Data Dokter & Tenaga Medis')

@section('content')
<div class="row g-4">
    <!-- Form Tambah Dokter -->
    <div class="col-md-4">
        <div class="card shadow-sm border-0">
            <div class="card-header bg-white py-3 fw-bold text-primary">
                <i class="fa-solid fa-user-plus me-1"></i> Tambah Dokter Baru
            </div>
            <div class="card-body">
                <form action="{{ route('admin.doctors.store') }}" method="POST">
                    @csrf
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Nama Lengkap (dengan Gelar)</label>
                        <input type="text" name="name" class="form-control" placeholder="dr. Nama Dokter" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Email Akun Login Dokter</label>
                        <input type="email" name="email" class="form-control" placeholder="dokter@example.com" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Nomor Telepon</label>
                        <input type="text" name="phone" class="form-control" placeholder="08123456789">
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Poliklinik / Spesialisasi</label>
                        <select name="specialization_id" class="form-select" required>
                            @foreach($specializations as $spec)
                                <option value="{{ $spec->id }}">{{ $spec->name }}</option>
                            @endforeach
                        </select>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Nomor Izin Praktik (SIP)</label>
                        <input type="text" name="license_number" class="form-control" placeholder="SIP-12345" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Biaya Konsultasi (Rp)</label>
                        <input type="number" name="consultation_fee" class="form-control" value="100000" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Biografi / Catatan</label>
                        <textarea name="bio" class="form-control" rows="2" placeholder="Biografi singkat dokter..."></textarea>
                    </div>
                    <button type="submit" class="btn btn-primary w-100">
                        <i class="fa-solid fa-save me-1"></i> Simpan Dokter Baru
                    </button>
                </form>
            </div>
        </div>
    </div>

    <!-- Tabel Daftar Dokter -->
    <div class="col-md-8">
        <div class="card shadow-sm border-0">
            <div class="card-header bg-white py-3 fw-bold text-primary">
                <i class="fa-solid fa-user-doctor me-1"></i> Daftar Dokter Rumah Sakit
            </div>
            <div class="card-body p-0">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Nama Dokter</th>
                            <th>Poliklinik</th>
                            <th>SIP</th>
                            <th>Biaya Konsultasi</th>
                            <th>Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($doctors as $doc)
                        <tr>
                            <td>
                                <div class="fw-bold">{{ $doc->user ? $doc->user->name : $doc->name }}</div>
                                <div class="small text-muted">{{ $doc->user ? $doc->user->email : '' }}</div>
                            </td>
                            <td><span class="badge bg-info text-dark">{{ $doc->specialization ? $doc->specialization->name : 'Umum' }}</span></td>
                            <td><code>{{ $doc->license_number }}</code></td>
                            <td class="fw-bold text-success">Rp {{ number_format($doc->consultation_fee, 0, ',', '.') }}</td>
                            <td>
                                <a href="{{ route('admin.doctors.schedules', $doc->id) }}" class="btn btn-sm btn-outline-primary">
                                    <i class="fa-solid fa-calendar-days me-1"></i> Atur Jadwal
                                </a>
                            </td>
                        </tr>
                        @empty
                        <tr>
                            <td colspan="5" class="text-center py-4 text-muted">Belum ada data dokter.</td>
                        </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>
@endsection
