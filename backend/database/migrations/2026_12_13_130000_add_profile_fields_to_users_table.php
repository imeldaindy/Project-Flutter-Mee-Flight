<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('phone', 20)->nullable()->unique()->after('email');
            $table->string('id_name')->nullable()->after('phone');
            $table->string('id_number', 30)->nullable()->after('id_name');
            $table->date('birth_date')->nullable()->after('id_number');
            $table->string('nationality', 100)->default('Indonesia')->after('birth_date');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropUnique(['phone']);
            $table->dropColumn(['phone', 'id_name', 'id_number', 'birth_date', 'nationality']);
        });
    }
};