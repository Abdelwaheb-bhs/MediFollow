<?php

use App\Http\Controllers\Api\AppointmentController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ChatController;
use App\Http\Controllers\Api\MaladeController;
use App\Http\Controllers\Api\PatientController;
use Illuminate\Support\Facades\Route;

Route::get('/test', function () {
    return response()->json(['message' => 'API is working']);
});

// Public authentication.
Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/user', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    // Clinic staff (doctors + secretaries).
    Route::middleware('role:doctor,secretary')->group(function () {
        Route::get('/malades', [MaladeController::class, 'index']);
        Route::post('/malades', [MaladeController::class, 'store']);
        Route::get('/malades/{id}', [MaladeController::class, 'show']);
        Route::put('/malades/{id}', [MaladeController::class, 'update']);
        Route::delete('/malades/{id}', [MaladeController::class, 'destroy']);

        Route::get('/patients', [PatientController::class, 'index']);
        Route::post('/patients', [PatientController::class, 'store']);
        Route::get('/patients/{id}', [PatientController::class, 'show']);
        Route::put('/patients/{id}', [PatientController::class, 'update']);
        Route::delete('/patients/{id}', [PatientController::class, 'destroy']);

        Route::get('/appointments', [AppointmentController::class, 'index']);
        Route::post('/appointments', [AppointmentController::class, 'store']);
        Route::get('/appointments/{appointment}', [AppointmentController::class, 'show']);
        Route::put('/appointments/{appointment}', [AppointmentController::class, 'update']);
        Route::delete('/appointments/{appointment}', [AppointmentController::class, 'destroy']);

        // AI assistant powered by NVIDIA NIM via the Laravel AI SDK.
        Route::post('/chat', [ChatController::class, 'store']);
    });
});
