<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Data bibliografi per judul. Stok dihitung dari tabel eksemplar.
        Schema::create('buku', function (Blueprint $table) {
            $table->id('id_buku');
            $table->foreignId('id_kategori')->constrained('kategori', 'id_kategori')->restrictOnDelete();
            $table->foreignId('id_penerbit')->constrained('penerbit', 'id_penerbit')->restrictOnDelete();
            $table->foreignId('id_jenis_koleksi')->constrained('jenis_koleksi', 'id_jenis_koleksi')->restrictOnDelete();
            $table->string('judul');
            $table->string('isbn', 20)->nullable();
            $table->string('nomor_panggil', 40)->nullable();
            $table->unsignedSmallInteger('tahun_terbit')->nullable();
            $table->unsignedSmallInteger('jumlah_halaman')->nullable();
            $table->string('bahasa', 40)->default('Indonesia');
            $table->string('cover', 500)->nullable();
            $table->text('sinopsis')->nullable();
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diubah_pada')->nullable();

            $table->index('judul');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('buku');
    }
};
