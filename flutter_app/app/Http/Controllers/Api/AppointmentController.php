<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Appointment;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AppointmentController extends Controller
{
    /**
     * List appointments with their patients.
     */
    public function index(Request $request): JsonResponse
    {
        $appointments = Appointment::with('patient')
            ->orderBy('date')
            ->orderBy('time')
            ->get();

        return response()->json($appointments);
    }

    /**
     * Create a new appointment booking.
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'patient_id' => 'required|integer|exists:malades,id',
            'date' => 'required|date|after_or_equal:today',
            'day' => 'nullable|string|max:20',
            'time' => 'required|date_format:H:i',
            'status' => 'nullable|in:scheduled,completed,canceled',
            'reason_for_visit' => 'nullable|string|max:255',
            'notes' => 'nullable|string|max:2000',
            'total_fee' => 'nullable|numeric|min:0',
        ]);

        $appointment = Appointment::create([
            ...$validated,
            'patient_id' => (int) $validated['patient_id'],
            'doctor_id' => $request->user()->isDoctor() ? $request->user()->id : null,
            'status' => $validated['status'] ?? 'scheduled',
            'total_fee' => $validated['total_fee'] ?? 0,
        ]);

        return response()->json($appointment->load('patient'), 201);
    }

    /**
     * Show a single appointment.
     */
    public function show(Appointment $appointment): JsonResponse
    {
        return response()->json($appointment->load('patient'));
    }

    /**
     * Update appointment status, notes or fee.
     */
    public function update(Request $request, Appointment $appointment): JsonResponse
    {
        $validated = $request->validate([
            'status' => 'sometimes|required|in:scheduled,completed,canceled',
            'reason_for_visit' => 'sometimes|nullable|string|max:255',
            'notes' => 'sometimes|nullable|string|max:2000',
            'total_fee' => 'sometimes|nullable|numeric|min:0',
            'canceled_at' => 'sometimes|nullable|date',
            'cancellation_reason' => 'sometimes|nullable|string|max:255',
        ]);

        $appointment->update($validated);

        return response()->json($appointment->load('patient'));
    }

    /**
     * Cancel an appointment (soft cancel by status, keeps history).
     */
    public function destroy(Request $request, Appointment $appointment): JsonResponse
    {
        if ($appointment->status !== 'canceled') {
            $appointment->update([
                'status' => 'canceled',
                'canceled_at' => now(),
                'cancellation_reason' => $request->input('cancellation_reason', 'Canceled by clinic staff'),
            ]);
        }

        return response()->json($appointment);
    }
}
