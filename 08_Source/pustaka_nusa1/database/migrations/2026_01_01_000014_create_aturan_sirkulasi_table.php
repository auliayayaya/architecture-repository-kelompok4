<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('aturan_sirkulasi', function (Blueprint $table) {
            $table->id('id_aturan_sirkulasi');
            $table->foreignId('id_user')->nullable()->constrained('users')->nullOnDelete();
            $table->string('nama_aturan', 100);
            $table->unsignedSmallInteger('masa_pinjam_hari')->default(7);
            $table->unsignedSmallInteger('hari_toleransi')->default(0);
            $table->unsignedSmallInteger('maks_buku_pinjam')->default(3);
            $table->unsignedInteger('tarif_denda_per_hari')->default(1000);
            $table->unsignedInteger('denda_maksimal')->default(50000);
            $table->unsignedInteger('denda_rusak')->default(25000);
            $table->unsignedInteger('denda_hilang')->default(75000);
            $table->boolean('aktif')->default(true);
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diubah_pada')->nullable();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('aturan_sirkulasi');
    }
};
