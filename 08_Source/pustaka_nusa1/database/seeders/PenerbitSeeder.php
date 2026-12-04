<?php

namespace Database\Seeders;

use App\Models\Penerbit;
use Illuminate\Database\Seeder;

class PenerbitSeeder extends Seeder
{
    public const DAFTAR = [
        'Erlangga' => 'Jakarta',
        'Penerbit Andi' => 'Yogyakarta',
        'Pusat Kurikulum dan Perbukuan' => 'Jakarta',
        'Pusat Perbukuan' => 'Jakarta',
        'Bina Media Perintis' => 'Medan',
        'Yudhistira' => 'Jakarta',
        'Grasindo' => 'Jakarta',
        'Intan Pariwara' => 'Klaten',
        'Yrama Widya' => 'Bandung',
        'Gramedia Pustaka Utama' => 'Jakarta',
        'Tiga Serangkai' => 'Solo',
        'Quadra' => 'Jakarta',
        'Platinum' => 'Jakarta',
        'Mediatama' => 'Surakarta',
        'Ganesha Exact' => 'Bandung',
        'Bumi Aksara' => 'Jakarta',
        'Armico' => 'Bandung',
        'Widya Duta Grafika' => 'Surakarta',
        'Pustaka Setia' => 'Bandung',
        'Remaja Rosdakarya' => 'Bandung',
        'Sinar Baru Algensindo' => 'Bandung',
        'Pakar Raya' => 'Bandung',
        'Esis' => 'Jakarta',
        'Kanisius' => 'Yogyakarta',
        'Pustaka Pelajar' => 'Yogyakarta',
        'Gelora Aksara Pratama' => 'Jakarta',
        'Rajawali Pers' => 'Depok',
        'Mizan' => 'Bandung',
        'Bentang Pustaka' => 'Yogyakarta',
        'Gema Insani' => 'Depok',
    ];

    public function run(): void
    {
        foreach (self::DAFTAR as $nama => $kota) {
            Penerbit::updateOrCreate(['nama_penerbit' => $nama], ['kota' => $kota]);
        }
    }
}
