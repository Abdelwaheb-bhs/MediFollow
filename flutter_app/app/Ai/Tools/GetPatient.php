<?php

namespace App\Ai\Tools;

use App\Models\Malade;
use App\Models\User;
use Illuminate\Contracts\JsonSchema\JsonSchema;
use Laravel\Ai\Contracts\Tool;
use Laravel\Ai\Tools\Request;
use Stringable;

class GetPatient implements Tool
{
    public function __construct(private User $user) {}

    public function name(): string
    {
        return 'get_patient';
    }

    public function description(): Stringable|string
    {
        return 'Get the full stored record of one patient (contact details, address, blood group and their appointment history). Requires the patient id.';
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

        $patient = Malade::with('appointments')->find($validated['patient_id']);

        if (! $patient) {
            return 'Patient #'.$validated['patient_id'].' was not found.';
        }

        return $patient->toJson();
    }
}
