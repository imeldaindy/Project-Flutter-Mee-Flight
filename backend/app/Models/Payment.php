<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Payment extends Model
{
    protected $fillable = [
        'user_id',
        'booking_id',
        'transaction_id',
        'method',
        'status',
        'extra_kg',
        'baggage_amount',
        'service_fee',
        'total',
        'passenger_names',
        'flight_label',
        'booking_code',
        'flight_date',
        'paid_at',
    ];

    protected function casts(): array
    {
        return [
            'extra_kg' => 'integer',
            'baggage_amount' => 'integer',
            'service_fee' => 'integer',
            'total' => 'integer',
            'passenger_names' => 'array',
            'flight_date' => 'date',
            'paid_at' => 'datetime',
        ];
    }
}