<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('denda', function (Blueprint $table) {
            $table->id('id_denda');
            $table->foreignId('id_pengembalian')->constrained('pengembalian', 'id_pengembalian')->restrictOnDelete();
            $table->foreignId('id_user')->nullable()->constrained('users')->nullOnDelete();
            $table->enum('jenis_denda', ['Terlambat', 'Rusak', 'Hilang']);
            $table->unsignedInteger('jumlah_denda');
            $table->enum('status_bayar', ['Belum Dibayar', 'Dibayar'])->default('Belum Dibayar');
            $table->date('tanggal_bayar')->nullable();
            $table->string('keterangan')->nullable();
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diubah_pada')->nullable();

            $table->index('status_bayar');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('denda');
    }
};
