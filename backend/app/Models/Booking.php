<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Booking extends Model
{
    protected $fillable = [
        'user_id',
        'code',
        'airline',
        'flight_number',
        'aircraft',
        'from_code',
        'from_name',
        'from_city',
        'to_code',
        'to_name',
        'to_city',
        'flight_date',
        'depart_time',
        'arrive_time',
        'duration',
        'boarding_time',
        'terminal',
        'gate',
        'boarding_group',
        'travel_class',
        'baggage_kg',
    ];

    protected function casts(): array
    {
        return [
            'flight_date' => 'date',
            'baggage_kg' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function passengers(): HasMany
    {
        return $this->hasMany(Passenger::class)->orderBy('id');
    }
}