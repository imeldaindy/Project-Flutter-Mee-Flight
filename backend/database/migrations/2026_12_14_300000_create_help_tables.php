<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('assistance_requests', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('title', 100);
            $table->string('location', 255);
            $table->text('note')->nullable();
            $table->string('status', 20)->default('processing');
            $table->timestamps();
        });

        Schema::create('complaint_tickets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('code', 10)->nullable()->unique();
            $table->string('title', 255);
            $table->string('category', 50);
            $table->string('booking_code', 10)->nullable();
            $table->text('description');
            $table->string('status', 20)->default('processing');
            $table->timestamps();
        });

        Schema::create('complaint_attachments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('complaint_ticket_id')->constrained()->cascadeOnDelete();
            $table->string('original_name', 255);
            $table->string('path', 500);
            $table->string('mime', 100)->nullable();
            $table->unsignedInteger('size');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('complaint_attachments');
        Schema::dropIfExists('complaint_tickets');
        Schema::dropIfExists('assistance_requests');
    }
};