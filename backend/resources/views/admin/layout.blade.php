<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>@yield('title', 'Admin RS') - RS Aman dan Damai</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- FontAwesome Icons -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body { background-color: #f8f9fa; font-family: 'Segoe UI', system-ui, -apple-system, sans-serif; }
        .sidebar { background-color: #0d6efd; min-height: 100vh; color: white; }
        .sidebar .nav-link { color: rgba(255,255,255,0.85); font-weight: 500; border-radius: 8px; margin-bottom: 4px; padding: 10px 16px; }
        .sidebar .nav-link:hover, .sidebar .nav-link.active { background-color: rgba(255,255,255,0.2); color: #fff; }
        .navbar-top { background-color: #ffffff; border-bottom: 1px solid #e9ecef; }
        .card-stat { border-radius: 12px; border: none; box-shadow: 0 2px 10px rgba(0,0,0,0.05); }
    </style>
</head>
<body>
    <div class="container-fluid">
        <div class="row">
            <!-- Sidebar Navigation -->
            <div class="col-md-3 col-lg-2 px-3 py-4 sidebar">
                <div class="d-flex align-items-center mb-4 px-2">
                    <i class="fa-solid fa-hospital fs-3 me-2"></i>
                    <span class="fs-5 fw-bold">RS Aman Damai</span>
                </div>
                <hr class="text-white-50">
                <ul class="nav nav-pills flex-column">
                    <li class="nav-item">
                        <a href="{{ route('admin.dashboard') }}" class="nav-link {{ request()->routeIs('admin.dashboard') ? 'active' : '' }}">
                            <i class="fa-solid fa-chart-line me-2"></i> Dashboard
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="{{ route('admin.payments') }}" class="nav-link {{ request()->routeIs('admin.payments') ? 'active' : '' }}">
                            <i class="fa-solid fa-receipt me-2"></i> Verifikasi Bayar
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="{{ route('admin.specializations') }}" class="nav-link {{ request()->routeIs('admin.specializations') ? 'active' : '' }}">
                            <i class="fa-solid fa-stethoscope me-2"></i> Poliklinik
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="{{ route('admin.doctors') }}" class="nav-link {{ request()->routeIs('admin.doctors*') ? 'active' : '' }}">
                            <i class="fa-solid fa-user-doctor me-2"></i> Dokter & Jadwal
                        </a>
                    </li>
                </ul>
                <hr class="text-white-50 mt-4">
                <div class="px-2 text-white-50 small">
                    <i class="fa-solid fa-shield-halved me-1"></i> Admin Web Dashboard<br>
                    RS Aman dan Damai &copy; 2026
                </div>
            </div>

            <!-- Main Content Area -->
            <div class="col-md-9 col-lg-10 ms-sm-auto px-md-4 py-4">
                <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pb-3 mb-3 border-bottom navbar-top p-3 rounded-3 shadow-sm">
                    <h1 class="h4 m-0 text-primary fw-bold">@yield('page-header', 'Dashboard Admin')</h1>
                    <div>
                        <span class="badge bg-primary fs-6"><i class="fa-solid fa-user-tie me-1"></i> Mode Admin Web</span>
                    </div>
                </div>

                @if(session('success'))
                    <div class="alert alert-success alert-dismissible fade show" role="alert">
                        <i class="fa-solid fa-circle-check me-2"></i> {{ session('success') }}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                @endif

                @yield('content')
            </div>
        </div>
    </div>

    <!-- Bootstrap 5 JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
