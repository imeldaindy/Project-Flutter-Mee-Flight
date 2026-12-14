<?php

use App\Http\Controllers\AdminApiController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\BookingController;
use App\Http\Controllers\HelpController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\PasswordResetController;
use App\Http\Controllers\PaymentController;
use Illuminate\Support\Facades\Route;

Route::get('/ping', function () {
    return response()->json([
        'app' => 'MeeFlight API',
        'status' => 'ok',
        'time' => now()->toIso8601String(),
    ]);
});

Route::post('/register', [AuthController::class, 'register']);
Route::post('/register/check', [AuthController::class, 'check'])->middleware('throttle:20,1');
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:10,1');

Route::post('/password/forgot', [PasswordResetController::class, 'forgot'])->middleware('throttle:5,1');
Route::post('/password/reset', [PasswordResetController::class, 'reset'])->middleware('throttle:5,1');

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/profile', [AuthController::class, 'updateProfile']);
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/bookings', [BookingController::class, 'index']);
    Route::post('/bookings', [BookingController::class, 'store']);
    Route::post('/bookings/sample', [BookingController::class, 'sample']);
    Route::post('/bookings/{booking}/passengers', [BookingController::class, 'addPassenger']);
    Route::post('/passengers/{passenger}', [BookingController::class, 'updatePassenger']);

    Route::get('/bookings/{booking}/seats', [BookingController::class, 'seats']);
    Route::post('/bookings/{booking}/seats/check', [BookingController::class, 'checkSeats']);
    Route::post('/bookings/{booking}/checkin', [BookingController::class, 'checkIn']);

    Route::get('/payments', [PaymentController::class, 'index']);
    Route::post('/payments', [PaymentController::class, 'store']);

    Route::get('/assistance-requests', [HelpController::class, 'assistanceIndex']);
    Route::post('/assistance-requests', [HelpController::class, 'assistanceStore']);

    Route::get('/complaints', [HelpController::class, 'complaintIndex']);
    Route::post('/complaints', [HelpController::class, 'complaintStore']);

    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::post('/notifications/read-all', [NotificationController::class, 'readAll']);
    Route::post('/notifications/{notification}/read', [NotificationController::class, 'read']);

    Route::middleware('admin')->prefix('admin')->group(function () {
        Route::get('/me', [AdminApiController::class, 'me']);
        Route::get('/data', [AdminApiController::class, 'data']);
        Route::post('/assistance/{assistanceRequest}/done', [AdminApiController::class, 'assistanceDone']);
        Route::post('/complaints/{complaintTicket}/done', [AdminApiController::class, 'complaintDone']);
        Route::post('/flights/{booking}', [AdminApiController::class, 'flightUpdate']);
        Route::get('/attachments/{attachment}', [AdminApiController::class, 'attachment']);
    });
});