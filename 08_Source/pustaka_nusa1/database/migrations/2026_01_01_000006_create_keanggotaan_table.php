<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('keanggotaan', function (Blueprint $table) {
            $table->id('id_keanggotaan');
            $table->foreignId('id_anggota')->constrained('anggota', 'id_anggota')->cascadeOnDelete();
            $table->foreignId('id_tahun_ajaran')->constrained('tahun_ajaran', 'id_tahun_ajaran')->restrictOnDelete();
            $table->foreignId('id_kelas')->constrained('kelas', 'id_kelas')->restrictOnDelete();
            $table->string('nomor_kartu', 30)->unique();
            $table->enum('status', ['Aktif', 'Nonaktif', 'Lulus'])->default('Aktif');
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diubah_pada')->nullable();

            $table->unique(['id_anggota', 'id_tahun_ajaran']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('keanggotaan');
    }
};
