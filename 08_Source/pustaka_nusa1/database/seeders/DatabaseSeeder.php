<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Urutan mengikuti ketergantungan FK:
     * peran -> users -> tahun_ajaran -> kelas -> jenis_koleksi -> aturan_sirkulasi
     * -> kategori -> penerbit -> buku (+pengarang, eksemplar) -> anggota & transaksi demo.
     */
    public function run(): void
    {
        $this->call([
            PeranSeeder::class,
            UserSeeder::class,
            TahunAjaranSeeder::class,
            KelasSeeder::class,
            JenisKoleksiSeeder::class,
            AturanSirkulasiSeeder::class,
            KategoriSeeder::class,
            PenerbitSeeder::class,
            BukuCsvSeeder::class,
            DemoDataSeeder::class,
        ]);
    }
}
