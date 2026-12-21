<?php

use App\Http\Controllers\Web\AdminWebController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'service' => 'REST API Rumah Sakit Aman dan Damai',
        'status' => 'online',
        'version' => 'v1',
        'health_check' => url('/api/v1/health'),
        'web_admin' => url('/admin'),
    ]);
});

Route::prefix('admin')->group(function () {
    Route::get('/', [AdminWebController::class, 'dashboard'])->name('admin.dashboard');

    Route::get('/specializations', [AdminWebController::class, 'specializations'])->name('admin.specializations');
    Route::post('/specializations', [AdminWebController::class, 'storeSpecialization'])->name('admin.specializations.store');

    Route::get('/doctors', [AdminWebController::class, 'doctors'])->name('admin.doctors');
    Route::post('/doctors', [AdminWebController::class, 'storeDoctor'])->name('admin.doctors.store');

    Route::get('/doctors/{doctorId}/schedules', [AdminWebController::class, 'schedules'])->name('admin.doctors.schedules');
    Route::post('/doctors/{doctorId}/schedules', [AdminWebController::class, 'storeSchedule'])->name('admin.doctors.schedules.store');

    Route::get('/payments', [AdminWebController::class, 'payments'])->name('admin.payments');
    Route::post('/payments/{paymentId}/approve', [AdminWebController::class, 'approvePayment'])->name('admin.payments.approve');
    Route::post('/payments/{paymentId}/reject', [AdminWebController::class, 'rejectPayment'])->name('admin.payments.reject');
});
