<?php

namespace Database\Factories;

use App\Models\Appointment;
use App\Models\Malade;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Appointment>
 */
class AppointmentFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'patient_id' => Malade::factory(),
            'date' => fake()->dateTimeBetween('now', '+1 month')->format('Y-m-d'),
            'time' => fake()->randomElement(['09:00', '10:00', '11:00', '14:00']),
            'status' => 'scheduled',
            'reason_for_visit' => fake()->randomElement(['Consultation', 'Follow-up', 'Checkup']),
            'total_fee' => fake()->randomFloat(2, 0, 5000),
        ];
    }
}
