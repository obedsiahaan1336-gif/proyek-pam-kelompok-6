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
    Route::post('/auth/register', [AuthController::class, 'register']);
    Route::post('/auth/login', [AuthController::class, 'login']);
    Route::post('/auth/google-login', [AuthController::class, 'googleLogin']);

    // Authenticated Endpoints (Dev Auth / Firebase Auth)
    Route::middleware('dev.auth')->group(function () {
        // Auth & Profile
        Route::get('/auth/me', [AuthController::class, 'me']);
        Route::get('/profile', [ProfileController::class, 'show']);
        Route::put('/profile', [ProfileController::class, 'update']);

        // Bookings & Actions
        Route::post('/bookings', [BookingController::class, 'store']);
        Route::get('/bookings', [BookingController::class, 'index']);
        Route::get('/bookings/{id}', [BookingController::class, 'show'])->whereNumber('id');
        Route::post('/bookings/{id}/payments', [PaymentController::class, 'store']);
        Route::get('/bookings/{id}/payments', [PaymentController::class, 'show']);
        Route::post('/bookings/{id}/cancel', [BookingActionController::class, 'cancel']);
        Route::post('/bookings/{id}/reschedule', [BookingActionController::class, 'reschedule']);

        // Riwayat & Ulasan
        Route::get('/history', [HistoryController::class, 'index']);
        Route::get('/history/{id}', [HistoryController::class, 'show'])->whereNumber('id');
        Route::post('/bookings/{id}/review', [ReviewController::class, 'store']);

        // Dokter Endpoints
        Route::get('/doctor/bookings', [DoctorPatientController::class, 'index']);
        Route::patch('/doctor/bookings/{id}/status', [DoctorPatientController::class, 'updateStatus']);
        Route::put('/doctor/bookings/{id}/medical-record', [MedicalRecordController::class, 'updateOrCreate']);
        Route::get('/doctor/bookings/{id}/medical-record', [MedicalRecordController::class, 'show']);

        // Admin Management Endpoints
        Route::get('/admin/summary', [AdminPaymentController::class, 'summary']);
        Route::get('/admin/specializations', [AdminSpecializationController::class, 'index']);
        Route::post('/admin/specializations', [AdminSpecializationController::class, 'store']);
        Route::put('/admin/specializations/{id}', [AdminSpecializationController::class, 'update']);
        Route::delete('/admin/specializations/{id}', [AdminSpecializationController::class, 'destroy']);

        Route::get('/admin/doctors', [AdminDoctorController::class, 'index']);
        Route::post('/admin/doctors', [AdminDoctorController::class, 'store']);
        Route::put('/admin/doctors/{id}', [AdminDoctorController::class, 'update']);
        Route::delete('/admin/doctors/{id}', [AdminDoctorController::class, 'destroy']);

        Route::post('/admin/doctors/{doctorId}/schedules', [AdminScheduleController::class, 'store']);
        Route::put('/admin/schedules/{id}', [AdminScheduleController::class, 'update']);
        Route::delete('/admin/schedules/{id}', [AdminScheduleController::class, 'destroy']);

        Route::get('/admin/payments', [AdminPaymentController::class, 'index']);
        Route::post('/admin/payments/{id}/approve', [AdminPaymentController::class, 'approve']);
        Route::post('/admin/payments/{id}/reject', [AdminPaymentController::class, 'reject']);
    });
});
