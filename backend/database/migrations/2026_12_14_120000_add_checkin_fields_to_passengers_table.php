<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('passengers', function (Blueprint $table) {
            $table->string('seat', 4)->nullable()->after('birth_date');
            $table->unsignedSmallInteger('extra_baggage_kg')->default(0)->after('seat');
            $table->timestamp('checked_in_at')->nullable()->after('extra_baggage_kg');
        });
    }

    public function down(): void
    {
        Schema::table('passengers', function (Blueprint $table) {
            $table->dropColumn(['seat', 'extra_baggage_kg', 'checked_in_at']);
        });
    }
};