<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Client extends Model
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
