<?php

namespace Database\Seeders;

use App\Models\Buku;
use App\Models\Eksemplar;
use App\Models\JenisKoleksi;
use App\Models\Kategori;
use App\Models\Penerbit;
use App\Models\Pengarang;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

/**
 * Mengimpor database/seeders/data/buku_pelajaran_sma.csv:
 *  - pengarang dipecah berdasarkan tanda "|" -> tabel pengarang + buku_pengarang
 *  - penerbit & kategori dicari/dibuat, jenis koleksi ditentukan dari judul
 *  - eksemplar dibuat sebanyak jumlah awal (4-8 salinan per judul)
 */
class BukuCsvSeeder extends Seeder
{
    public function run(): void
    {
        $path = database_path('seeders/data/buku_pelajaran_sma.csv');
        $csv = fopen($path, 'r');
        $header = fgetcsv($csv);
        $header[0] = preg_replace('/^\xEF\xBB\xBF/', '', $header[0]);

        $jenis = JenisKoleksi::pluck('id_jenis_koleksi', 'nama_jenis');
        $nomor = 0;

        DB::transaction(function () use ($csv, $header, $jenis, &$nomor) {
            while (($baris = fgetcsv($csv)) !== false) {
                if (count($baris) !== count($header)) {
                    continue;
                }
                $item = array_combine($header, array_map('trim', $baris));
                $nomor++;

                $kategori = Kategori::firstOrCreate(
                    ['nama_kategori' => $item['kategori']],
                    ['kode_kategori' => 'KTG'.str_pad((string) (Kategori::max('id_kategori') + 1), 3, '0', STR_PAD_LEFT), 'kode_klasifikasi' => '000']
                );

                $namaPenerbit = $item['penerbit'] === 'Andi' ? 'Penerbit Andi' : $item['penerbit'];
                $penerbit = Penerbit::firstOrCreate(['nama_penerbit' => $namaPenerbit]);

                $panduan = stripos($item['judul'], 'Panduan Guru') !== false;
                $penulis = array_values(array_filter(array_map('trim', explode('|', $item['pengarang']))));
                $penulis = $penulis ?: ['Tim Penulis'];

                $huruf = strtoupper(substr(preg_replace('/[^A-Za-z]/', '', $penulis[0]), 0, 3));

                $buku = Buku::create([
                    'id_kategori' => $kategori->id_kategori,
                    'id_penerbit' => $penerbit->id_penerbit,
                    'id_jenis_koleksi' => $jenis[$panduan ? 'Buku Panduan Guru' : 'Buku Teks Pelajaran'],
                    'judul' => $item['judul'],
                    'nomor_panggil' => trim(($kategori->kode_klasifikasi ?: '000').' '.$huruf),
                    'tahun_terbit' => (int) $item['tahun'] ?: null,
                    'bahasa' => 'Indonesia',
                    'cover' => $item['cover'] ?: null,
                    'sinopsis' => $item['sinopsis'] ?: null,
                ]);

                $sync = [];
                foreach ($penulis as $i => $nama) {
                    $pengarang = Pengarang::firstOrCreate(['nama_pengarang' => $nama]);
                    $sync[$pengarang->id_pengarang] = ['urutan' => $i + 1];
                }
                $buku->pengarang()->sync($sync);

                $rak = 'Rak '.chr(65 + ($kategori->id_kategori % 26));
                foreach (range(1, 4 + ($nomor % 5)) as $urut) {
                    Eksemplar::create([
                        'id_buku' => $buku->id_buku,
                        'kode_barcode' => sprintf('B%06d-%02d', $buku->id_buku, $urut),
                        'kondisi' => 'Baik',
                        'status' => 'Tersedia',
                        'rak' => $rak,
                    ]);
                }
            }
        });

        fclose($csv);
    }
}
