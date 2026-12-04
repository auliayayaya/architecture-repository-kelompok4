<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('kelas', function (Blueprint $table) {
            $table->id('id_kelas');
            $table->foreignId('id_tahun_ajaran')->constrained('tahun_ajaran', 'id_tahun_ajaran')->restrictOnDelete();
            $table->enum('tingkat', ['X', 'XI', 'XII']);
            $table->enum('jurusan', ['IPA', 'IPS']);
            $table->unsignedTinyInteger('nomor_rombel');
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diubah_pada')->nullable();

            $table->unique(['id_tahun_ajaran', 'tingkat', 'jurusan', 'nomor_rombel']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('kelas');
    }
};
