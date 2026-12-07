<?php

namespace App\Ai\Tools;

use App\Models\Malade;
use App\Models\User;
use Illuminate\Contracts\JsonSchema\JsonSchema;
use Laravel\Ai\Contracts\Tool;
use Laravel\Ai\Tools\Request;
use Stringable;

class ListPatientAppointments implements Tool
{
    public function __construct(private User $user) {}

    public function name(): string
    {
        return 'list_patient_appointments';
    }

    public function description(): Stringable|string
    {
        return 'List the appointments of one patient (date, time, status, reason). Requires the patient id.';
    }

    public function schema(JsonSchema $schema): array
    {
        return [
            'patient_id' => $schema->integer()->required(),
        ];
    }

    public function handle(Request $request): Stringable|string
    {
        $validated = $request->validate([
            'patient_id' => 'required|integer|min:1',
        ]);

        $patient = Malade::find($validated['patient_id']);

        if (! $patient) {
            return 'Patient #'.$validated['patient_id'].' was not found.';
        }

        $appointments = $patient->appointments()
            ->orderBy('date')
            ->orderBy('time')
            ->get(['id', 'date', 'time', 'status', 'reason_for_visit', 'notes', 'total_fee']);

        if ($appointments->isEmpty()) {
            return 'Patient '.$patient->firstName.' '.$patient->lastName.' has no appointments.';
        }

        return $appointments->toJson();
    }
}
