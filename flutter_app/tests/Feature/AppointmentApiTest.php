<?php

use App\Models\Appointment;
use App\Models\Malade;
use App\Models\User;

use function Pest\Laravel\getJson;

it('books an appointment for a patient', function () {
    $doctor = User::factory()->doctor()->create();
    $patient = Malade::factory()->create();
    $token = $doctor->createToken('test')->plainTextToken;

    $payload = [
        'patient_id' => $patient->id,
        'date' => now()->addDay()->toDateString(),
        'day' => 'Monday',
        'time' => '09:00',
        'reason_for_visit' => 'Consultation',
    ];

    $response = $this->withToken($token)->postJson('/api/appointments', $payload);

    $response->assertCreated()
        ->assertJsonPath('patient_id', $patient->id)
        ->assertJsonPath('status', 'scheduled')
        ->assertJsonPath('doctor_id', $doctor->id);

    $this->assertDatabaseHas('appointments', [
        'patient_id' => $patient->id,
        'time' => '09:00',
    ]);
});

it('lists appointments with the patient relation', function () {
    $user = User::factory()->secretary()->create();
    Appointment::factory()->count(2)->create();

    $response = $this->withToken($user->createToken('test')->plainTextToken)
        ->getJson('/api/appointments');

    $response->assertOk()->assertJsonCount(2);

    expect($response->json('0.patient'))->not->toBeNull();
});

it('validates appointment payloads', function () {
    $user = User::factory()->secretary()->create();

    $this->withToken($user->createToken('test')->plainTextToken)
        ->postJson('/api/appointments', [
            'date' => now()->addDay()->toDateString(),
            'time' => 'not-a-time',
        ])->assertUnprocessable();
});

it('rejects appointments in the past', function () {
    $user = User::factory()->doctor()->create();
    $patient = Malade::factory()->create();

    $this->withToken($user->createToken('test')->plainTextToken)
        ->postJson('/api/appointments', [
            'patient_id' => $patient->id,
            'date' => now()->subDay()->toDateString(),
            'time' => '09:00',
        ])->assertUnprocessable();
});

it('requires authentication for appointments', function () {
    getJson('/api/appointments')->assertUnauthorized();
});

it('cancels an appointment instead of deleting the row', function () {
    $user = User::factory()->secretary()->create();
    $appointment = Appointment::factory()->create();

    $this->withToken($user->createToken('test')->plainTextToken)
        ->deleteJson("/api/appointments/{$appointment->id}")
        ->assertOk()
        ->assertJsonPath('status', 'canceled');

    $this->assertDatabaseHas('appointments', [
        'id' => $appointment->id,
        'status' => 'canceled',
    ]);
});

it('forbids unknown roles from clinic data', function () {
    $user = User::factory()->create(['role' => 'admin']);
    $patient = Malade::factory()->create();

    $this->withToken($user->createToken('test')->plainTextToken)
        ->getJson("/api/malades/{$patient->id}")
        ->assertForbidden();
});
