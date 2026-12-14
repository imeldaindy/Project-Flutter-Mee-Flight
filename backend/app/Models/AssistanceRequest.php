<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AssistanceRequest extends Model
{
    protected $fillable = [
        'user_id',
        'title',
        'location',
        'note',
        'status',
    ];
}