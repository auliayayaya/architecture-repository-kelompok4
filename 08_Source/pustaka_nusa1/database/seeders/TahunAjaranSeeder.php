<?php

namespace Database\Seeders;

use App\Models\TahunAjaran;
use Illuminate\Database\Seeder;

class TahunAjaranSeeder extends Seeder
{
    public function run(): void
    {
        $aktif = now()->month >= 7 ? now()->year : now()->year - 1;

        foreach (range($aktif - 4, $aktif) as $mulai) {
            TahunAjaran::updateOrCreate(
                ['kode_tahun_ajaran' => $mulai.'/'.($mulai + 1)],
                [
                    'tanggal_mulai' => "{$mulai}-07-15",
                    'tanggal_selesai' => ($mulai + 1).'-06-30',
                    'aktif' => $mulai === $aktif,
                ]
            );
        }
    }
}
