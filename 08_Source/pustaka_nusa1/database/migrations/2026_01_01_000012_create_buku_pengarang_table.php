<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('buku_pengarang', function (Blueprint $table) {
            $table->foreignId('id_buku')->constrained('buku', 'id_buku')->cascadeOnDelete();
            $table->foreignId('id_pengarang')->constrained('pengarang', 'id_pengarang')->restrictOnDelete();
            $table->unsignedTinyInteger('urutan')->default(1);

            $table->primary(['id_buku', 'id_pengarang']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('buku_pengarang');
    }
};
