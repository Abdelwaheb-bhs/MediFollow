<?php

use App\Models\Malade;
use App\Models\User;

use function Pest\Laravel\deleteJson;
use function Pest\Laravel\getJson;
use function Pest\Laravel\postJson;

it('lists patients for authenticated staff', function () {
    $user = User::factory()->secretary()->create();
    Malade::factory()->count(3)->create();

    $response = $this->withToken($user->createToken('test')->plainTextToken)
        ->getJson('/api/malades');

    $response->assertOk()->assertJsonCount(3);
});

it('requires authentication to list patients', function () {
    getJson('/api/malades')->assertUnauthorized();
});

it('creates a patient', function () {
    $user = User::factory()->doctor()->create();

    $payload = [
        'firstName' => 'Amina',
        'lastName' => 'Benali',
        'sex' => 'Female',
        'groupS' => 'A+',
        'address' => 'Algiers',
        'civilization' => 'Citizen',
        'email' => 'amina@example.com',
        'phone' => '+213600000001',
    ];

    $response = $this->withToken($user->createToken('test')->plainTextToken)
        ->postJson('/api/malades', $payload);

    $response->assertCreated()->assertJsonPath('firstName', 'Amina');
    $this->assertDatabaseHas('malades', ['email' => 'amina@example.com']);
});

it('validates patient creation', function () {
    $user = User::factory()->doctor()->create();

    $this->withToken($user->createToken('test')->plainTextToken)
        ->postJson('/api/malades', ['firstName' => 'Only'])
        ->assertUnprocessable();
});

it('updates a patient', function () {
    $user = User::factory()->secretary()->create();
    $patient = Malade::factory()->create();

    $response = $this->withToken($user->createToken('test')->plainTextToken)
        ->putJson("/api/malades/{$patient->id}", [
            'firstName' => 'Updated',
            'lastName' => $patient->lastName,
            'sex' => $patient->sex,
            'groupS' => $patient->groupS,
            'address' => $patient->address,
            'civilization' => $patient->civilization,
            'email' => $patient->email,
            'phone' => $patient->phone,
        ]);

    $response->assertOk()->assertJsonPath('firstName', 'Updated');
});

it('deletes a patient', function () {
    $user = User::factory()->doctor()->create();
    $patient = Malade::factory()->create();

    deleteJson("/api/malades/{$patient->id}", [], [
        'Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken,
    ])->assertNoContent();

    $this->assertModelMissing($patient);
});

it('shows a single patient', function () {
    $user = User::factory()->secretary()->create();
    $patient = Malade::factory()->create();

    getJson("/api/malades/{$patient->id}", [
        'Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken,
    ])->assertOk()->assertJsonPath('id', $patient->id);
});

it('rejects malformed patient payloads', function () {
    $user = User::factory()->doctor()->create();

    postJson('/api/malades', ['firstName' => str_repeat('x', 300)], [
        'Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken,
    ])->assertUnprocessable();
});
