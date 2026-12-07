<?php

use App\Models\User;

use function Pest\Laravel\postJson;

it('logs in a staff member and returns a token', function () {
    $user = User::factory()->doctor()->create([
        'email' => 'doctor@ecabinet.test',
        'password' => 'password',
    ]);

    $response = postJson('/api/login', [
        'email' => 'doctor@ecabinet.test',
        'password' => 'password',
    ]);

    $response->assertOk()
        ->assertJsonStructure(['token', 'token_type', 'user' => ['id', 'name', 'email', 'role']])
        ->assertJsonPath('user.role', 'doctor');
});

it('rejects invalid credentials', function () {
    User::factory()->secretary()->create([
        'email' => 'secretary@ecabinet.test',
        'password' => 'password',
    ]);

    postJson('/api/login', [
        'email' => 'secretary@ecabinet.test',
        'password' => 'wrong-password',
    ])->assertUnprocessable();
});

it('returns the authenticated user for a valid token', function () {
    $user = User::factory()->secretary()->create();

    $this->withToken($user->createToken('test')->plainTextToken)
        ->getJson('/api/user')
        ->assertOk()
        ->assertJsonPath('email', $user->email);
});

it('requires authentication for /api/user', function () {
    $this->getJson('/api/user')->assertUnauthorized();
});

it('logs out and revokes the current token', function () {
    $user = User::factory()->doctor()->create();
    $token = $user->createToken('test')->plainTextToken;

    $this->withToken($token)->postJson('/api/logout')->assertOk();

    // The token row must be gone from the database.
    expect($user->tokens()->count())->toBe(0);

    // Force a fresh auth manager: guards are cached per test process,
    // while real HTTP requests boot a new application each time.
    app('auth')->forgetGuards();

    $this->withToken($token)->getJson('/api/user')->assertUnauthorized();
});
