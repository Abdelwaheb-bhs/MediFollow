<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Malade extends Model
{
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
}
