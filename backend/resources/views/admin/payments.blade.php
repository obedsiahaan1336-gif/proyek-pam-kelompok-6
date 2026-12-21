@extends('admin.layout')

@section('title', 'Verifikasi Pembayaran')
@section('page-header', 'Verifikasi Pembayaran Bukti Transfer')

@section('content')
<div class="card shadow-sm border-0">
    <div class="card-header bg-white py-3 fw-bold text-primary">
        <i class="fa-solid fa-receipt me-1"></i> Daftar Transfer Pembayaran Pasien
    </div>
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light">
                    <tr>
                        <th>Kode Booking</th>
                        <th>Pasien</th>
                        <th>Dokter</th>
                        <th>Bank & Pengirim</th>
                        <th>Jumlah Transfer</th>
                        <th>Bukti Transfer</th>
                        <th>Status</th>
                        <th>Aksi Verifikasi</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($payments as $p)
                    @php $b = $p->booking; @endphp
                    <tr>
                        <td class="fw-bold text-primary">{{ $b ? $b->booking_code : 'BK-000' }}</td>
                        <td>{{ $b && $b->patient ? $b->patient->name : 'Pasien' }}</td>
                        <td>{{ $b && $b->doctor && $b->doctor->user ? $b->doctor->user->name : 'Dokter' }}</td>
                        <td>
                            <div><strong>{{ $p->bank_name }}</strong></div>
                            <small class="text-muted">A.N: {{ $p->sender_name }}</small>
                        </td>
                        <td class="fw-bold text-success">Rp {{ number_format($p->amount, 0, ',', '.') }}</td>
                        <td>
                            @if($p->proof_url)
                                <a href="{{ asset($p->proof_url) }}" target="_blank" class="btn btn-sm btn-outline-info">
                                    <i class="fa-solid fa-image me-1"></i> Lihat Bukti
                                </a>
                            @else
                                <span class="badge bg-secondary">Tanpa Foto</span>
                            @endif
                        </td>
                        <td>
                            @if($p->status == 'disetujui')
                                <span class="badge bg-success">Disetujui</span>
                            @elseif($p->status == 'menunggu_verifikasi')
                                <span class="badge bg-warning text-dark">Menunggu Verifikasi</span>
                            @else
                                <span class="badge bg-danger">Ditolak</span>
                            @endif
                        </td>
                        <td>
                            @if($p->status == 'menunggu_verifikasi')
                                <div class="d-flex gap-1">
                                    <form action="{{ route('admin.payments.approve', $p->id) }}" method="POST">
                                        @csrf
                                        <button type="submit" class="btn btn-sm btn-success fw-semibold">
                                            <i class="fa-solid fa-check me-1"></i> Setujui
                                        </button>
                                    </form>

                                    <button type="button" class="btn btn-sm btn-danger fw-semibold" data-bs-toggle="modal" data-bs-target="#rejectModal{{ $p->id }}">
                                        <i class="fa-solid fa-times me-1"></i> Tolak
                                    </button>
                                </div>

                                <!-- Modal Tolak Pembayaran -->
                                <div class="modal fade" id="rejectModal{{ $p->id }}" tabindex="-1">
                                    <div class="modal-dialog">
                                        <div class="modal-content">
                                            <form action="{{ route('admin.payments.reject', $p->id) }}" method="POST">
                                                @csrf
                                                <div class="modal-header bg-danger text-white">
                                                    <h5 class="modal-title">Tolak Pembayaran Booking {{ $b ? $b->booking_code : '' }}</h5>
                                                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                                                </div>
                                                <div class="modal-body">
                                                    <label class="form-label fw-bold">Alasan Penolakan (Wajib):</label>
                                                    <textarea name="rejection_note" class="form-control" rows="3" placeholder="Misal: Bukti transfer buram/tidak terbaca..." required></textarea>
                                                </div>
                                                <div class="modal-footer">
                                                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Batal</button>
                                                    <button type="submit" class="btn btn-danger">Proses Penolakan</button>
                                                </div>
                                            </form>
                                        </div>
                                    </div>
                                </div>
                            @else
                                <span class="text-muted small">Selesai</span>
                            @endif
                        </td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="8" class="text-center py-4 text-muted">Belum ada riwayat pembayaran transfer.</td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>
@endsection
