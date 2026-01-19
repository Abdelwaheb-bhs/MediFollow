<?php


namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Faker\Factory as Faker;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run()
    {
        $faker = Faker::create();

        $genders = ['Male', 'Female'];
        $bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
        $civilizations = ['Citizen', 'Resident', 'Visitor'];

        $data = [];

        for ($i = 0; $i < 15; $i++) {
            $data[] = [
                'firstName' => $faker->firstName,
                'lastName' => $faker->lastName,
                'sex' => $faker->randomElement($genders),
                'groupS' => $faker->randomElement($bloodGroups),
                'address' => $faker->address,
                'civilization' => $faker->randomElement($civilizations),
                'email' => $faker->unique()->safeEmail,
                'phone' => $faker->phoneNumber,
                'created_at' => now(),
                'updated_at' => now(),
            ];
        }

        DB::table('malades')->insert($data);
    }
}