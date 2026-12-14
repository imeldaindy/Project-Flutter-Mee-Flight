<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('booking_id')->constrained()->cascadeOnDelete();
            $table->string('transaction_id', 20)->unique();
            $table->string('method', 30);
            $table->string('status', 20)->default('paid');
            $table->unsignedSmallInteger('extra_kg');
            $table->unsignedInteger('baggage_amount');
            $table->unsignedInteger('service_fee');
            $table->unsignedInteger('total');
            $table->json('passenger_names');
            $table->string('flight_label', 100);
            $table->string('booking_code', 10);
            $table->date('flight_date');
            $table->timestamp('paid_at');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payments');
    }
};