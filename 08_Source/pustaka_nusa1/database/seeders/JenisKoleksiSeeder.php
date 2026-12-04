<?php

namespace Database\Seeders;

use App\Models\JenisKoleksi;
use Illuminate\Database\Seeder;

class JenisKoleksiSeeder extends Seeder
{
    public function run(): void
    {
        foreach ([
            ['Buku Teks Pelajaran', true],
            ['Buku Pengayaan', true],
            ['Buku Fiksi', true],
            ['Buku Panduan Guru', false],
            ['Buku Referensi', false],
            ['Majalah dan Jurnal', false],
        ] as [$nama, $pinjam]) {
            JenisKoleksi::updateOrCreate(['nama_jenis' => $nama], ['dapat_dipinjam' => $pinjam]);
        }
    }
}
