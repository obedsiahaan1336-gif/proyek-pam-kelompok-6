<?php

use App\Http\Controllers\Api\V1\AdminDoctorController;
use App\Http\Controllers\Api\V1\AdminPaymentController;
use App\Http\Controllers\Api\V1\AdminScheduleController;
use App\Http\Controllers\Api\V1\AdminSpecializationController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\BookingActionController;
use App\Http\Controllers\Api\V1\BookingController;
use App\Http\Controllers\Api\V1\DoctorController;
use App\Http\Controllers\Api\V1\DoctorPatientController;
use App\Http\Controllers\Api\V1\HealthController;
use App\Http\Controllers\Api\V1\HistoryController;
use App\Http\Controllers\Api\V1\HospitalController;
use App\Http\Controllers\Api\V1\MedicalRecordController;
use App\Http\Controllers\Api\V1\PaymentController;
use App\Http\Controllers\Api\V1\ProfileController;
use App\Http\Controllers\Api\V1\ReviewController;
use App\Http\Controllers\Api\V1\SpecializationController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API v1 — Rumah Sakit Aman dan Damai
|--------------------------------------------------------------------------
| Kontrak lengkap: ../../docs/kontrak-api.md
*/

Route::prefix('v1')->group(function () {
    // Public Endpoints
    Route::get('/health', HealthController::class);
    Route::get('/hospital', [HospitalController::class, 'show']);
    Route::get('/specializations', [SpecializationController::class, 'index']);
    Route::get('/doctors', [DoctorController::class, 'index']);
    Route::get('/doctors/{id}', [DoctorController::class, 'show'])->whereNumber('id');
    Route::get('/doctors/{id}/schedules', [DoctorController::class, 'schedules'])->whereNumber('id');
    Route::get('/doctors/{id}/reviews', [ReviewController::class, 'doctorReviews'])->whereNumber('id');

    // F01: tukar Firebase ID Token (email/password atau Google) dengan data user + role.
    // Token diverifikasi di AuthController; akun pasien dibuat otomatis saat pertama kali.
    Route::post('/auth/firebase', [AuthController::class, 'firebase']);

    // Semua endpoint di bawah wajib "Authorization: Bearer <Firebase ID Token>".
    Route::middleware('firebase.auth')->group(function () {
        // Semua role yang sudah masuk
        Route::get('/auth/me', [AuthController::class, 'me']);
        Route::get('/profile', [ProfileController::class, 'show']);
        Route::get('/bookings/{id}', [BookingController::class, 'show'])->whereNumber('id');
        Route::get('/bookings/{id}/payments', [PaymentController::class, 'show']);
        // Kepemilikan booking (atau admin) diperiksa di controller.
        Route::post('/bookings/{id}/cancel', [BookingActionController::class, 'cancel']);

        // Pasien
        Route::middleware('role:pasien')->group(function () {
            Route::put('/profile', [ProfileController::class, 'update']);
            Route::post('/bookings', [BookingController::class, 'store']);
            Route::get('/bookings', [BookingController::class, 'index']);
            Route::post('/bookings/{id}/payments', [PaymentController::class, 'store']);
            Route::post('/bookings/{id}/reschedule', [BookingActionController::class, 'reschedule']);
            Route::get('/history', [HistoryController::class, 'index']);
            Route::get('/history/{id}', [HistoryController::class, 'show'])->whereNumber('id');
            Route::post('/bookings/{id}/review', [ReviewController::class, 'store']);
        });

        // Dokter
        Route::middleware('role:dokter')->prefix('doctor')->group(function () {
            Route::get('/bookings', [DoctorPatientController::class, 'index']);
            Route::patch('/bookings/{id}/status', [DoctorPatientController::class, 'updateStatus']);
            Route::put('/bookings/{id}/medical-record', [MedicalRecordController::class, 'updateOrCreate']);
            Route::get('/bookings/{id}/medical-record', [MedicalRecordController::class, 'show']);
        });

        // Admin
        Route::middleware('role:admin')->prefix('admin')->group(function () {
            Route::get('/summary', [AdminPaymentController::class, 'summary']);

            Route::get('/specializations', [AdminSpecializationController::class, 'index']);
            Route::post('/specializations', [AdminSpecializationController::class, 'store']);
            Route::put('/specializations/{id}', [AdminSpecializationController::class, 'update']);
            Route::delete('/specializations/{id}', [AdminSpecializationController::class, 'destroy']);

            Route::get('/doctors', [AdminDoctorController::class, 'index']);
            Route::post('/doctors', [AdminDoctorController::class, 'store']);
            Route::put('/doctors/{id}', [AdminDoctorController::class, 'update']);
            Route::delete('/doctors/{id}', [AdminDoctorController::class, 'destroy']);

            Route::post('/doctors/{doctorId}/schedules', [AdminScheduleController::class, 'store']);
            Route::put('/schedules/{id}', [AdminScheduleController::class, 'update']);
            Route::delete('/schedules/{id}', [AdminScheduleController::class, 'destroy']);

            Route::get('/payments', [AdminPaymentController::class, 'index']);
            Route::post('/payments/{id}/approve', [AdminPaymentController::class, 'approve']);
            Route::post('/payments/{id}/reject', [AdminPaymentController::class, 'reject']);
        });
    });
});