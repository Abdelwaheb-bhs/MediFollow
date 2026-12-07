<?php

use App\Ai\Agents\PatientAssistant;
use App\Ai\Tools\GetPatient;
use App\Ai\Tools\SearchPatients;
use App\Models\Malade;
use App\Models\User;
use Laravel\Ai\Tools\Request;

use function Pest\Laravel\postJson;

it('answers patient questions through the AI assistant', function () {
    $doctor = User::factory()->doctor()->create();
    $patient = Malade::factory()->create([
        'firstName' => 'Amina',
        'lastName' => 'Benali',
    ]);

    PatientAssistant::fake(["Amina Benali is a Female patient with blood group {$patient->groupS}."]);

    $response = postJson('/api/chat', [
        'message' => 'What is the blood group of Amina Benali?',
    ], [
        'Authorization' => 'Bearer '.$doctor->createToken('test')->plainTextToken,
    ]);

    $response->assertOk()->assertJsonStructure(['reply']);

    expect($response->json('reply'))->toContain('Amina Benali');

    PatientAssistant::assertPrompted(fn ($prompt) => str_contains($prompt->prompt, 'Amina Benali'));
});

it('includes patient context when a patient is selected', function () {
    $secretary = User::factory()->secretary()->create();
    $patient = Malade::factory()->create();

    PatientAssistant::fake(['Here is the stored information.']);

    postJson('/api/chat', [
        'message' => 'Summarize this patient.',
        'patient_id' => $patient->id,
    ], [
        'Authorization' => 'Bearer '.$secretary->createToken('test')->plainTextToken,
    ])->assertOk();

    PatientAssistant::assertPrompted(
        fn ($prompt) => str_contains($prompt->prompt, "#{$patient->id}")
    );
});

it('validates chat payloads', function () {
    $user = User::factory()->doctor()->create();

    $this->withToken($user->createToken('test')->plainTextToken)
        ->postJson('/api/chat', ['message' => 'x'])
        ->assertUnprocessable();
});

it('requires authentication for chat', function () {
    postJson('/api/chat', ['message' => 'Hello doctor'])
        ->assertUnauthorized();
});

it('searches patients tool only returns stored patients', function () {
    $user = User::factory()->doctor()->create();
    $patient = Malade::factory()->create(['firstName' => 'UniqueName']);

    $tool = new SearchPatients($user);
    $result = (string) $tool->handle(new Request(['query' => 'UniqueName']));

    $decoded = json_decode($result, true);

    expect($decoded)->toBeArray()
        ->and(collect($decoded)->pluck('firstName'))->toContain('UniqueName');
});

it('reports missing patients gracefully in the get_patient tool', function () {
    $user = User::factory()->doctor()->create();

    $tool = new GetPatient($user);
    $result = (string) $tool->handle(new Request(['patient_id' => 9999]));

    expect($result)->toContain('was not found');
});
