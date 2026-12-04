<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('jenis_koleksi', function (Blueprint $table) {
            $table->id('id_jenis_koleksi');
            $table->string('nama_jenis', 80)->unique();
            $table->boolean('dapat_dipinjam')->default(true);
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diubah_pada')->nullable();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('jenis_koleksi');
    }
};
