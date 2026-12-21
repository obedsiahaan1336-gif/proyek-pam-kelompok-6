@extends('admin.layout')

@section('title', 'Dashboard Admin')
@section('page-header', 'Ringkasan Dashboard Admin')

@section('content')
<div class="row g-3 mb-4">
    <div class="col-md-3">
        <div class="card card-stat bg-warning text-dark p-3">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-uppercase small fw-bold">Menunggu Verifikasi</div>
                    <div class="fs-2 fw-bold">{{ $pendingPayments }}</div>
                </div>
                <i class="fa-solid fa-clock-rotate-left fs-1 opacity-50"></i>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card card-stat bg-success text-white p-3">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-uppercase small fw-bold">Booking Terkonfirmasi</div>
                    <div class="fs-2 fw-bold">{{ $confirmedToday }}</div>
                </div>
                <i class="fa-solid fa-circle-check fs-1 opacity-50"></i>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card card-stat bg-primary text-white p-3">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-uppercase small fw-bold">Booking Hari Ini</div>
                    <div class="fs-2 fw-bold">{{ $totalBookingsToday }}</div>
                </div>
                <i class="fa-solid fa-calendar-day fs-1 opacity-50"></i>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card card-stat bg-info text-white p-3">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-uppercase small fw-bold">Total Dokter Aktif</div>
                    <div class="fs-2 fw-bold">{{ $totalDoctors }}</div>
                </div>
                <i class="fa-solid fa-user-doctor fs-1 opacity-50"></i>
            </div>
        </div>
    </div>
</div>

<div class="card shadow-sm border-0">
    <div class="card-header bg-white py-3 fw-bold text-primary">
        <i class="fa-solid fa-list me-2"></i> 10 Booking Janji Temu Terbaru
    </div>
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light">
                    <tr>
                        <th>Kode Booking</th>
                        <th>Pasien</th>
                        <th>Dokter</th>
                        <th>Tanggal Janji Temu</th>
                        <th>Antrean</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($recentBookings as $b)
                    <tr>
                        <td class="fw-bold text-primary">{{ $b->booking_code }}</td>
                        <td>{{ $b->patient ? $b->patient->name : 'Pasien' }}</td>
                        <td>{{ $b->doctor && $b->doctor->user ? $b->doctor->user->name : 'Dokter' }}</td>
                        <td>{{ $b->appointment_date }}</td>
                        <td>
                            @if($b->queue_number)
                                <span class="badge bg-primary fs-6">#{{ $b->queue_number }}</span>
                            @else
                                <span class="text-muted">-</span>
                            @endif
                        </td>
                        <td>
                            @if($b->status == 'terkonfirmasi')
                                <span class="badge bg-success">Terkonfirmasi</span>
                            @elseif($b->status == 'menunggu_verifikasi')
                                <span class="badge bg-warning text-dark">Menunggu Verifikasi</span>
                            @elseif($b->status == 'menunggu_pembayaran')
                                <span class="badge bg-secondary">Menunggu Pembayaran</span>
                            @elseif($b->status == 'selesai')
                                <span class="badge bg-info">Selesai</span>
                            @else
                                <span class="badge bg-danger">{{ $b->status }}</span>
                            @endif
                        </td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="6" class="text-center py-4 text-muted">Belum ada booking janji temu.</td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>
@endsection
