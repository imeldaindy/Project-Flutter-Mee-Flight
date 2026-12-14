<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Passenger extends Model
{
    protected $fillable = [
        'booking_id',
        'name',
        'category',
        'is_primary',
        'id_type',
        'id_number',
        'birth_date',
        'seat',
        'extra_baggage_kg',
        'checked_in_at',
    ];

    protected function casts(): array
    {
        return [
            'is_primary' => 'boolean',
            'birth_date' => 'date',
            'extra_baggage_kg' => 'integer',
            'checked_in_at' => 'datetime',
        ];
    }

    public function booking(): BelongsTo
    {
        return $this->belongsTo(Booking::class);
    }
}