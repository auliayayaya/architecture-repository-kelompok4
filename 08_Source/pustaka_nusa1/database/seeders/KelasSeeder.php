<?php

namespace Database\Seeders;

use App\Models\Kelas;
use App\Models\TahunAjaran;
use Illuminate\Database\Seeder;

class KelasSeeder extends Seeder
{
    /** Kelas dibuat untuk tahun ajaran aktif dan satu tahun sebelumnya. */
    public function run(): void
    {
        $tahun = TahunAjaran::orderByDesc('tanggal_mulai')->limit(2)->get();

        foreach ($tahun as $ta) 
            foreach (['X', 'XI', 'XII'] as $tingkat) {
                foreach (['IPA', 'IPS'] as $jurusan) {
                    foreach (range(1, 4) as $no) {
                        Kelas::updateOrCreate([
                            'id_tahun_ajaran' => $ta->id_tahun_ajaran,
                            'tingkat' => $tingkat,
                            'jurusan' => $jurusan,
                            'nomor_rombel' => $no,
                        ]);
                }
            }
        }
    }

}