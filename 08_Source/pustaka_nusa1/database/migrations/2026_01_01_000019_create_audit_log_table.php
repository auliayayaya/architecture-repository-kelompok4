<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('audit_log', function (Blueprint $table) {
            $table->id('id_audit_log');
            $table->foreignId('id_user')->nullable()->constrained('users')->nullOnDelete();
            $table->string('aksi', 30);
            $table->string('nama_tabel', 60)->nullable();
            $table->string('id_data', 40)->nullable();
            $table->string('keterangan')->nullable();
            $table->string('ip_address', 45)->nullable();
            $table->timestamp('dibuat_pada')->nullable();

            $table->index('aksi');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('audit_log');
    }
};
