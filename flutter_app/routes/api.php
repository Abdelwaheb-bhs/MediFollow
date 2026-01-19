<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\MaladeController;
use App\Http\Controllers\Api\ProductController;
use App\Http\Controllers\Api\ClientController;
use App\Http\Controllers\Api\PatientController;

Route::get('/test', function () {
    return response()->json(['message' => 'API is working']);
});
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

