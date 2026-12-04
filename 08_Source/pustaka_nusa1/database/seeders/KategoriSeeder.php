<?php

namespace Database\Seeders;

use App\Models\Kategori;
use Illuminate\Database\Seeder;

class KategoriSeeder extends Seeder
{
    /** nama => [kode klasifikasi DDC, keterangan] */
    public const DAFTAR = [
        'Matematika' => ['510', 'Buku pelajaran Matematika.'],
        'Bahasa Indonesia' => ['410', 'Buku pelajaran Bahasa Indonesia.'],
        'Bahasa Inggris' => ['420', 'Buku pelajaran Bahasa Inggris.'],
        'Fisika' => ['530', 'Buku pelajaran Fisika.'],
        'Kimia' => ['540', 'Buku pelajaran Kimia.'],
        'Biologi' => ['570', 'Buku pelajaran Biologi.'],
        'Informatika' => ['004', 'Buku pelajaran Informatika.'],
        'Sejarah' => ['900', 'Buku pelajaran Sejarah.'],
        'Geografi' => ['910', 'Buku pelajaran Geografi.'],
        'Ekonomi' => ['330', 'Buku pelajaran Ekonomi.'],
        'Sosiologi' => ['300', 'Buku pelajaran Sosiologi.'],
        'Pendidikan Pancasila' => ['320', 'Pendidikan kewarganegaraan dan Pancasila.'],
        'Pendidikan Agama Islam' => ['297', 'Pendidikan agama Islam dan budi pekerti.'],
        'Pendidikan Agama Kristen' => ['230', 'Pendidikan agama Kristen dan budi pekerti.'],
        'Pendidikan Agama Katolik' => ['282', 'Pendidikan agama Katolik dan budi pekerti.'],
        'Pendidikan Agama Hindu' => ['294.5', 'Pendidikan agama Hindu dan budi pekerti.'],
        'Pendidikan Agama Buddha' => ['294.3', 'Pendidikan agama Buddha dan budi pekerti.'],
        'Pendidikan Agama Khonghucu' => ['299.512', 'Pendidikan agama Khonghucu dan budi pekerti.'],
        'PJOK' => ['796', 'Pendidikan jasmani, olahraga, dan kesehatan.'],
        'Seni Rupa' => ['700', 'Pendidikan seni rupa.'],
        'Seni Musik' => ['780', 'Pendidikan seni musik.'],
        'Seni Tari' => ['793.3', 'Pendidikan seni tari.'],
        'Seni Teater' => ['792', 'Pendidikan seni teater.'],
        'Prakarya dan Kewirausahaan' => ['658.11', 'Prakarya dan kewirausahaan.'],
        'Antropologi' => ['301', 'Buku pelajaran Antropologi.'],
        'Bahasa Arab' => ['492.7', 'Buku pelajaran Bahasa Arab.'],
        'Bahasa Jepang' => ['495.6', 'Buku pelajaran Bahasa Jepang.'],
        'Bahasa Mandarin' => ['495.1', 'Buku pelajaran Bahasa Mandarin.'],
        'Bahasa Jerman' => ['430', 'Buku pelajaran Bahasa Jerman.'],
        'Bimbingan Konseling' => ['371.4', 'Bimbingan dan konseling siswa.'],
    ];

    public function run(): void
    {
        $no = 1;
        foreach (self::DAFTAR as $nama => [$ddc, $keterangan]) {
            Kategori::updateOrCreate(['nama_kategori' => $nama], [
                'kode_kategori' => sprintf('KTG%03d', $no++),
                'kode_klasifikasi' => $ddc,
                'rak' => 'Rak '.substr($ddc, 0, 1).'00',
                'keterangan' => $keterangan,
            ]);
        }
    }
}
