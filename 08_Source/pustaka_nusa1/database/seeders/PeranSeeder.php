<?php

namespace Database\Seeders;

use App\Models\Peran;
use Illuminate\Database\Seeder;

class PeranSeeder extends Seeder
{
    public function run(): void
    {
        foreach ([
            ['ADMIN', 'Admin Perpustakaan'],
            ['KEPALA', 'Kepala Perpustakaan'],
            ['SISWA', 'Siswa'],
        ] as [$kode, $nama]) {
            Peran::updateOrCreate(['kode_peran' => $kode], ['nama_peran' => $nama]);
        }
    }
}
