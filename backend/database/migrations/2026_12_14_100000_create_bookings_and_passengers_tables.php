<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('bookings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('code', 10);
            $table->string('airline', 100);
            $table->string('flight_number', 20);
            $table->string('aircraft', 100)->nullable();
            $table->string('from_code', 3);
            $table->string('from_name', 100);
            $table->string('from_city', 100);
            $table->string('to_code', 3);
            $table->string('to_name', 100);
            $table->string('to_city', 100);
            $table->date('flight_date');
            $table->string('depart_time', 5);
            $table->string('arrive_time', 5);
            $table->string('duration', 20);
            $table->string('boarding_time', 5);
            $table->string('terminal', 10)->nullable();
            $table->string('gate', 10)->nullable();
            $table->string('boarding_group', 5)->nullable();
            $table->string('travel_class', 30)->default('Economy');
            $table->unsignedSmallInteger('baggage_kg')->default(20);
            $table->timestamps();

            $table->unique(['user_id', 'airline', 'code']);
        });

        Schema::create('passengers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('booking_id')->constrained()->cascadeOnDelete();
            $table->string('name');
            $table->string('category', 30)->default('Dewasa');
            $table->boolean('is_primary')->default(false);
            $table->string('id_type', 20)->default('KTP');
            $table->string('id_number', 30)->nullable();
            $table->date('birth_date')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('passengers');
        Schema::dropIfExists('bookings');
    }
};