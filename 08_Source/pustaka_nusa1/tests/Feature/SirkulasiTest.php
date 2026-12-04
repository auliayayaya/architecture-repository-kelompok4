<?php

namespace Tests\Feature;

use App\Models\Anggota;
use App\Models\AturanSirkulasi;
use App\Models\Buku;
use App\Models\Eksemplar;
use App\Models\JenisKoleksi;
use App\Models\Kategori;
use App\Models\Kelas;
use App\Models\Keanggotaan;
use App\Models\Penerbit;
use App\Models\Peran;
use App\Models\TahunAjaran;
use App\Models\User;
use App\Services\SirkulasiException;
use App\Services\SirkulasiService;
use Carbon\Carbon;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SirkulasiTest extends TestCase
{
    use RefreshDatabase;

    private User $petugas;
    private Keanggotaan $keanggotaan;
    private Eksemplar $eksemplar;

    protected function setUp(): void
    {
        parent::setUp();

        $peran = Peran::create(['kode_peran' => 'ADMIN', 'nama_peran' => 'Admin']);
        $this->petugas = User::create(['id_peran' => $peran->id_peran, 'name' => 'A', 'email' => 'a@uji.test', 'password' => 'rahasia123', 'aktif' => true]);

        $ta = TahunAjaran::create(['kode_tahun_ajaran' => '2026/2027', 'tanggal_mulai' => '2026-07-15', 'tanggal_selesai' => '2027-06-30', 'aktif' => true]);
        $kelas = Kelas::create(['id_tahun_ajaran' => $ta->id_tahun_ajaran, 'tingkat' => 'X', 'jurusan' => 'IPA', 'nomor_rombel' => 1]);
        $anggota = Anggota::create(['kode_anggota' => 'AGT-1', 'nis' => '1', 'nama' => 'Siswa Uji', 'jenis_kelamin' => 'Laki-laki']);
        $this->keanggotaan = Keanggotaan::create([
            'id_anggota' => $anggota->id_anggota, 'id_tahun_ajaran' => $ta->id_tahun_ajaran,
            'id_kelas' => $kelas->id_kelas, 'nomor_kartu' => 'K-1', 'status' => 'Aktif',
        ]);

        $buku = Buku::create([
            'id_kategori' => Kategori::create(['kode_kategori' => 'K1', 'nama_kategori' => 'Matematika'])->id_kategori,
            'id_penerbit' => Penerbit::create(['nama_penerbit' => 'Erlangga'])->id_penerbit,
            'id_jenis_koleksi' => JenisKoleksi::create(['nama_jenis' => 'Buku Teks', 'dapat_dipinjam' => true])->id_jenis_koleksi,
            'judul' => 'Matematika X',
        ]);
        $this->eksemplar = Eksemplar::create(['id_buku' => $buku->id_buku, 'kode_barcode' => 'B000001-01']);

        AturanSirkulasi::create([
            'nama_aturan' => 'Uji', 'masa_pinjam_hari' => 7, 'hari_toleransi' => 1, 'maks_buku_pinjam' => 3,
            'tarif_denda_per_hari' => 1000, 'denda_maksimal' => 4000, 'denda_rusak' => 25000, 'denda_hilang' => 75000, 'aktif' => true,
        ]);
    }

    public function test_pinjam_mengubah_status_eksemplar_dan_menghitung_jatuh_tempo(): void
    {
        $p = app(SirkulasiService::class)->pinjam($this->keanggotaan, ['B000001-01'], $this->petugas, Carbon::parse('2026-11-01'));

        $this->assertSame('2026-11-08', $p->detail->first()->tanggal_jatuh_tempo->toDateString());
        $this->assertSame('Dipinjam', $this->eksemplar->fresh()->status);
    }

    public function test_eksemplar_yang_sedang_dipinjam_ditolak(): void
    {
        $service = app(SirkulasiService::class);
        $service->pinjam($this->keanggotaan, ['B000001-01'], $this->petugas, Carbon::parse('2026-11-01'));

        $this->expectException(SirkulasiException::class);
        $service->pinjam($this->keanggotaan, ['B000001-01'], $this->petugas);
    }

    public function test_pengembalian_terlambat_membuat_denda_otomatis_dengan_batas_maksimal(): void
    {
        $service = app(SirkulasiService::class);
        $p = $service->pinjam($this->keanggotaan, ['B000001-01'], $this->petugas, Carbon::parse('2026-11-01'));

        // jatuh tempo 8 Nov, kembali 14 Nov = 6 hari - toleransi 1 = 5 hari -> 5000, dibatasi 4000
        $k = $service->kembalikan($p->detail->first(), $this->petugas, 'Baik', Carbon::parse('2026-11-14'));

        $this->assertSame(5, $k->hari_terlambat);
        $this->assertSame(4000, (int) $k->denda->sum('jumlah_denda'));
        $this->assertSame('Tersedia', $this->eksemplar->fresh()->status);
    }

    public function test_buku_hilang_membuat_denda_hilang(): void
    {
        $service = app(SirkulasiService::class);
        $p = $service->pinjam($this->keanggotaan, ['B000001-01'], $this->petugas, Carbon::parse('2026-11-01'));

        $k = $service->kembalikan($p->detail->first(), $this->petugas, 'Hilang', Carbon::parse('2026-11-05'));

        $this->assertSame(75000, (int) $k->denda->where('jenis_denda', 'Hilang')->sum('jumlah_denda'));
        $this->assertSame('Hilang', $this->eksemplar->fresh()->status);
    }
}
