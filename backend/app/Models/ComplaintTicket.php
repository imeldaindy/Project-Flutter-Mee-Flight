<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class ComplaintTicket extends Model
{
    protected $fillable = [
        'user_id',
        'code',
        'title',
        'category',
        'booking_code',
        'description',
        'status',
    ];

    public function attachments(): HasMany
    {
        return $this->hasMany(ComplaintAttachment::class)->orderBy('id');
    }
}