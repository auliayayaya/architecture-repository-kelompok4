<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('peminjaman', function (Blueprint $table) {
            $table->id('id_peminjaman');
            $table->string('kode_peminjaman', 30)->unique();
            $table->foreignId('id_keanggotaan')->constrained('keanggotaan', 'id_keanggotaan')->restrictOnDelete();
            $table->foreignId('id_user')->constrained('users')->restrictOnDelete();
            $table->date('tanggal_pinjam');
            $table->string('catatan')->nullable();
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diubah_pada')->nullable();

            $table->index('tanggal_pinjam');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('peminjaman');
    }
};
