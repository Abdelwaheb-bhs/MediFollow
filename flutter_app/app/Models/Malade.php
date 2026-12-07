<?php

namespace App\Models;

use Database\Factories\MaladeFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Malade extends Model
{
    /** @use HasFactory<MaladeFactory> */
    use HasFactory;

    protected $fillable = [
        'firstName',
        'lastName',
        'sex',
        'groupS',
        'address',
        'civilization',
        'email',
        'phone',
    ];

    public function appointments(): HasMany
    {
        return $this->hasMany(Appointment::class, 'patient_id');
    }
}
