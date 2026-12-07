<?php

namespace Database\Seeders;

use App\Models\Malade;
use App\Models\User;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        User::factory()->doctor()->create([
            'name' => 'Dr. Demo',
            'email' => 'doctor@ecabinet.test',
        ]);

        User::factory()->secretary()->create([
            'name' => 'Secretary Demo',
            'email' => 'secretary@ecabinet.test',
        ]);

        Malade::factory()->count(6)->create();
    }
}
