<?php

namespace Database\Factories;

use App\Models\Malade;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Malade>
 */
class MaladeFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'firstName' => fake()->firstName(),
            'lastName' => fake()->lastName(),
            'sex' => fake()->randomElement(['Male', 'Female']),
            'groupS' => fake()->randomElement(['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-']),
            'address' => fake()->address(),
            'civilization' => fake()->randomElement(['Citizen', 'Resident']),
            'email' => fake()->unique()->safeEmail(),
            'phone' => fake()->unique()->e164PhoneNumber(),
        ];
    }
}
