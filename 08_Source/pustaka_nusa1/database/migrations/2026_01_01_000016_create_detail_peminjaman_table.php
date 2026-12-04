<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('detail_peminjaman', function (Blueprint $table) {
            $table->id('id_detail_peminjaman');
            $table->foreignId('id_peminjaman')->constrained('peminjaman', 'id_peminjaman')->cascadeOnDelete();
            $table->foreignId('id_eksemplar')->constrained('eksemplar', 'id_eksemplar')->restrictOnDelete();
            $table->foreignId('id_aturan_sirkulasi')->constrained('aturan_sirkulasi', 'id_aturan_sirkulasi')->restrictOnDelete();
            $table->date('tanggal_jatuh_tempo');
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diubah_pada')->nullable();

            $table->unique(['id_peminjaman', 'id_eksemplar']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('detail_peminjaman');
    }
};
