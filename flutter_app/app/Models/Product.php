<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Product extends Model
{
    // Specify which fields can be mass-assigned
    protected $fillable = [
        'name', 
        'description', 
        'price'
    ];

   
}