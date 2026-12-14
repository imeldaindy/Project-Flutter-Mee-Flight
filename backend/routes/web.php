<?php

use App\Http\Controllers\AdminController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::prefix('admin')->name('admin.')->group(function () {
    Route::get('/masuk', [AdminController::class, 'showLogin'])->name('login');
    Route::post('/masuk', [AdminController::class, 'login'])
        ->middleware('throttle:10,1')
        ->name('login.submit');

    Route::middleware('admin')->group(function () {
        Route::get('/', [AdminController::class, 'dashboard'])->name('dashboard');
        Route::post('/keluar', [AdminController::class, 'logout'])->name('logout');

        Route::get('/bantuan', [AdminController::class, 'assistanceIndex'])->name('assistance');
        Route::post('/bantuan/{assistanceRequest}/selesai', [AdminController::class, 'assistanceDone'])
            ->name('assistance.done');

        Route::get('/keluhan', [AdminController::class, 'complaintsIndex'])->name('complaints');
        Route::get('/keluhan/{complaintTicket}', [AdminController::class, 'complaintShow'])
            ->name('complaints.show');
        Route::post('/keluhan/{complaintTicket}/selesai', [AdminController::class, 'complaintDone'])
            ->name('complaints.done');

        Route::get('/lampiran/{attachment}', [AdminController::class, 'attachment'])
            ->name('attachment');

        Route::get('/penerbangan', [AdminController::class, 'flightsIndex'])->name('flights');
        Route::post('/penerbangan/{booking}', [AdminController::class, 'flightUpdate'])
            ->name('flights.update');
    });
});