@extends('admin.layout')

@section('title', 'Kelola Poliklinik')
@section('page-header', 'Kelola Poliklinik & Spesialisasi')

@section('content')
<div class="row g-4">
    <!-- Form Tambah -->
    <div class="col-md-4">
        <div class="card shadow-sm border-0">
            <div class="card-header bg-white py-3 fw-bold text-primary">
                <i class="fa-solid fa-plus-circle me-1"></i> Tambah Poliklinik
            </div>
            <div class="card-body">
                <form action="{{ route('admin.specializations.store') }}" method="POST">
                    @csrf
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Nama Spesialisasi</label>
                        <input type="text" name="name" class="form-control" placeholder="Misal: Gigi, Jantung, Anak" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Deskripsi Poliklinik</label>
                        <textarea name="description" class="form-control" rows="3" placeholder="Pemeriksaan kesehatan spesialisasi..."></textarea>
                    </div>
                    <button type="submit" class="btn btn-primary w-100">
                        <i class="fa-solid fa-save me-1"></i> Simpan Poliklinik
                    </button>
                </form>
            </div>
        </div>
    </div>

    <!-- Tabel Daftar Poliklinik -->
    <div class="col-md-8">
        <div class="card shadow-sm border-0">
            <div class="card-header bg-white py-3 fw-bold text-primary">
                <i class="fa-solid fa-stethoscope me-1"></i> Daftar Poliklinik Rumah Sakit
            </div>
            <div class="card-body p-0">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>ID</th>
                            <th>Nama Spesialisasi</th>
                            <th>Deskripsi</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($specializations as $s)
                        <tr>
                            <td>{{ $s->id }}</td>
                            <td class="fw-bold">{{ $s->name }}</td>
                            <td>{{ $s->description ?? '-' }}</td>
                            <td>
                                @if($s->is_active)
                                    <span class="badge bg-success">Aktif</span>
                                @else
                                    <span class="badge bg-secondary">Nonaktif</span>
                                @endif
                            </td>
                        </tr>
                        @empty
                        <tr>
                            <td colspan="4" class="text-center py-4 text-muted">Belum ada data poliklinik.</td>
                        </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>
@endsection
