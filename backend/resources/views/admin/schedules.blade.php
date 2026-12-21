@extends('admin.layout')

@section('title', 'Jadwal Dokter')
@section('page-header')
    Jadwal Praktik: {{ $doctor->user ? $doctor->user->name : 'Dokter' }}
    <span class="badge bg-info fs-6 ms-2">{{ $doctor->specialization ? $doctor->specialization->name : 'Umum' }}</span>
@endsection

@section('content')
@php
    $daysMap = [1 => 'Senin', 2 => 'Selasa', 3 => 'Rabu', 4 => 'Kamis', 5 => 'Jumat', 6 => 'Sabtu', 7 => 'Minggu'];
@endphp

<div class="mb-3">
    <a href="{{ route('admin.doctors') }}" class="btn btn-outline-secondary btn-sm">
        <i class="fa-solid fa-arrow-left me-1"></i> Kembali ke Daftar Dokter
    </a>
</div>

<div class="row g-4">
    <!-- Form Tambah Jadwal -->
    <div class="col-md-4">
        <div class="card shadow-sm border-0">
            <div class="card-header bg-white py-3 fw-bold text-primary">
                <i class="fa-solid fa-plus-circle me-1"></i> Tambah Jadwal Praktik
            </div>
            <div class="card-body">
                <form action="{{ route('admin.doctors.schedules.store', $doctor->id) }}" method="POST">
                    @csrf
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Hari Praktik</label>
                        <select name="day_of_week" class="form-select" required>
                            @foreach($daysMap as $code => $name)
                                <option value="{{ $code }}">{{ $name }}</option>
                            @endforeach
                        </select>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Jam Mulai</label>
                        <input type="text" name="start_time" class="form-control" placeholder="09:00" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Jam Selesai</label>
                        <input type="text" name="end_time" class="form-control" placeholder="12:00" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Kuota Pasien</label>
                        <input type="number" name="quota" class="form-control" value="10" required>
                    </div>
                    <button type="submit" class="btn btn-primary w-100">
                        <i class="fa-solid fa-save me-1"></i> Simpan Jadwal Praktik
                    </button>
                </form>
            </div>
        </div>
    </div>

    <!-- Tabel Jadwal Dokter -->
    <div class="col-md-8">
        <div class="card shadow-sm border-0">
            <div class="card-header bg-white py-3 fw-bold text-primary">
                <i class="fa-solid fa-clock me-1"></i> Jadwal Praktik Mingguan
            </div>
            <div class="card-body p-0">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Hari</th>
                            <th>Jam Praktik</th>
                            <th>Kuota Pasien</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($schedules as $sch)
                        <tr>
                            <td class="fw-bold">{{ $daysMap[$sch->day_of_week] ?? 'Hari' }}</td>
                            <td>{{ $sch->start_time }} - {{ $sch->end_time }} WIB</td>
                            <td><span class="badge bg-primary fs-6">{{ $sch->quota }} Pasien</span></td>
                            <td>
                                @if($sch->is_active)
                                    <span class="badge bg-success">Aktif</span>
                                @else
                                    <span class="badge bg-secondary">Nonaktif</span>
                                @endif
                            </td>
                        </tr>
                        @empty
                        <tr>
                            <td colspan="4" class="text-center py-4 text-muted">Belum ada jadwal praktik untuk dokter ini.</td>
                        </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>
@endsection
