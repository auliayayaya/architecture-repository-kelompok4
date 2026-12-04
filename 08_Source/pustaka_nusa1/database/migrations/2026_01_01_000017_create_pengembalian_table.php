<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pengembalian', function (Blueprint $table) {
            $table->id('id_pengembalian');
            $table->foreignId('id_detail_peminjaman')->unique()->constrained('detail_peminjaman', 'id_detail_peminjaman')->restrictOnDelete();
            $table->foreignId('id_user')->constrained('users')->restrictOnDelete();
            $table->date('tanggal_kembali');
            $table->unsignedSmallInteger('hari_terlambat')->default(0);
            $table->enum('kondisi_kembali', ['Baik', 'Rusak Ringan', 'Rusak Berat', 'Hilang'])->default('Baik');
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diubah_pada')->nullable();

            $table->index('tanggal_kembali');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pengembalian');
    }
};
