<?php

namespace Database\Seeders;

use App\Models\AturanSirkulasi;
use App\Models\User;
use Illuminate\Database\Seeder;

class AturanSirkulasiSeeder extends Seeder
{
    public function run(): void
    {
        AturanSirkulasi::updateOrCreate(['nama_aturan' => 'Aturan Standar Siswa'], [
            'id_user' => User::where('email', 'admin@perpus.test')->value('id'),
            'masa_pinjam_hari' => 7,
            'hari_toleransi' => 0,
            'maks_buku_pinjam' => 5,
            'tarif_denda_per_hari' => 2000,
            'denda_maksimal' => 50000,
            'denda_rusak' => 25000,
            'denda_hilang' => 75000,
            'aktif' => true,
        ]);

    }
}
