<?php

namespace App\Http\Controllers;

use App\Models\Anggota;
use App\Models\Buku;
use App\Models\Denda;
use App\Models\DetailPeminjaman;
use App\Models\Kategori;
use App\Models\Pengembalian;
use Illuminate\Http\Request;

class LaporanController extends Controller
{
    /** kode => [judul, ikon] */
    public const JENIS = [
        'buku' => ['Laporan Data Buku', 'book'],
        'kategori' => ['Laporan Data Kategori Buku', 'tag'],
        'anggota' => ['Laporan Data Anggota', 'users'],
        'peminjaman' => ['Laporan Peminjaman', 'swap'],
        'pengembalian' => ['Laporan Pengembalian', 'logout'],
        'denda' => ['Laporan Data Denda', 'coin'],
    ];

    public function index(Request $request)
    {
        [$bulan, $tahun] = $this->periode($request);

        return view('laporan.index', [
            'bulan' => $bulan,
            'tahun' => $tahun,
            'daftarTahun' => range(now()->year + 1, 2020),
            'jenis' => self::JENIS,
        ]);
    }

    public function show(Request $request, string $jenis)
    {
        [$bulan, $tahun] = $this->periode($request);
        $laporan = $this->{'laporan'.ucfirst($jenis)}($bulan, $tahun);
        $laporan['judul'] = self::JENIS[$jenis][0];

        if ($request->query('format') === 'csv') {
            return response()->streamDownload(function () use ($laporan) {
                $out = fopen('php://output', 'w');
                fwrite($out, "\xEF\xBB\xBF"); // BOM agar Excel membaca UTF-8
                fputcsv($out, $laporan['kolom']);
                foreach ($laporan['baris'] as $baris) {
                    fputcsv($out, $baris);
                }
                fclose($out);
            }, "laporan-{$jenis}-{$tahun}-".str_pad((string) $bulan, 2, '0', STR_PAD_LEFT).'.csv', ['Content-Type' => 'text/csv; charset=UTF-8']);
        }

        return view('laporan.show', $laporan + compact('bulan', 'tahun', 'jenis'));
    }

    private function periode(Request $request): array
    {
        $bulan = max(1, min(12, $request->integer('bulan', now()->month)));
        $tahun = max(2020, min(now()->year + 1, $request->integer('tahun', now()->year)));

        return [$bulan, $tahun];
    }

    private function laporanBuku(int $bulan, int $tahun): array
    {
        $buku = Buku::with(['kategori', 'penerbit', 'pengarang'])->denganStok()
            ->whereYear('dibuat_pada', $tahun)->whereMonth('dibuat_pada', $bulan)
            ->orderBy('judul')->get();

        return [
            'kolom' => ['No', 'Judul', 'Pengarang', 'Penerbit', 'Kategori', 'Tahun', 'Eksemplar', 'Tersedia'],
            'baris' => $buku->values()->map(fn ($b, $i) => [
                $i + 1, $b->judul, $b->namaPengarang(' | '), $b->penerbit->nama_penerbit, $b->kategori->nama_kategori,
                $b->tahun_terbit ?? '-', $b->jumlah_eksemplar, $b->jumlah_tersedia,
            ])->all(),
            'ringkasan' => ['Judul buku ditambahkan' => $buku->count(), 'Total eksemplar' => $buku->sum('jumlah_eksemplar')],
        ];
    }

    private function laporanKategori(int $bulan, int $tahun): array
    {
        $kategori = Kategori::withCount('buku')
            ->whereYear('dibuat_pada', $tahun)->whereMonth('dibuat_pada', $bulan)
            ->orderBy('nama_kategori')->get();

        return [
            'kolom' => ['No', 'Kode', 'Nama kategori', 'Klasifikasi DDC', 'Jumlah judul'],
            'baris' => $kategori->values()->map(fn ($k, $i) => [$i + 1, $k->kode_kategori, $k->nama_kategori, $k->kode_klasifikasi ?: '-', $k->buku_count])->all(),
            'ringkasan' => ['Kategori ditambahkan' => $kategori->count()],
        ];
    }

    private function laporanAnggota(int $bulan, int $tahun): array
    {
        $anggota = Anggota::with(['user', 'keanggotaanAktif.kelas', 'keanggotaanAktif.tahunAjaran'])
            ->whereYear('dibuat_pada', $tahun)->whereMonth('dibuat_pada', $bulan)
            ->orderBy('nama')->get();

        return [
            'kolom' => ['No', 'Kode', 'NIS', 'Nama', 'Jenis kelamin', 'Kelas', 'Tahun ajaran', 'Nomor kartu', 'Akun'],
            'baris' => $anggota->values()->map(fn ($a, $i) => [
                $i + 1, $a->kode_anggota, $a->nis, $a->nama, $a->jenis_kelamin,
                $a->keanggotaanAktif?->kelas?->nama_kelas ?? '-',
                $a->keanggotaanAktif?->tahunAjaran?->kode_tahun_ajaran ?? '-',
                $a->keanggotaanAktif?->nomor_kartu ?? '-',
                $a->user ? 'Terhubung' : 'Belum',
            ])->all(),
            'ringkasan' => ['Anggota terdaftar' => $anggota->count(), 'Sudah punya akun' => $anggota->whereNotNull('id_user')->count()],
        ];
    }

    private function laporanPeminjaman(int $bulan, int $tahun): array
    {
        $detail = DetailPeminjaman::with(['peminjaman.keanggotaan.anggota', 'eksemplar.buku', 'pengembalian'])
            ->whereHas('peminjaman', fn ($q) => $q->whereYear('tanggal_pinjam', $tahun)->whereMonth('tanggal_pinjam', $bulan))
            ->orderByDesc('id_detail_peminjaman')->get();

        return [
            'kolom' => ['No', 'Kode pinjam', 'Tanggal pinjam', 'Anggota', 'Judul buku', 'Barcode', 'Jatuh tempo', 'Status'],
            'baris' => $detail->values()->map(fn ($d, $i) => [
                $i + 1, $d->peminjaman->kode_peminjaman, tgl($d->peminjaman->tanggal_pinjam),
                $d->peminjaman->keanggotaan->anggota->nama, $d->eksemplar->buku->judul, $d->eksemplar->kode_barcode,
                tgl($d->tanggal_jatuh_tempo),
                $d->pengembalian ? 'Dikembalikan' : ($d->tanggal_jatuh_tempo->lt(today()) ? 'Terlambat' : 'Dipinjam'),
            ])->all(),
            'ringkasan' => [
                'Buku dipinjam' => $detail->count(),
                'Masih dipinjam' => $detail->filter(fn ($d) => ! $d->pengembalian)->count(),
            ],
        ];
    }

    private function laporanPengembalian(int $bulan, int $tahun): array
    {
        $kembali = Pengembalian::with(['denda', 'detail.eksemplar.buku', 'detail.peminjaman.keanggotaan.anggota'])
            ->whereYear('tanggal_kembali', $tahun)->whereMonth('tanggal_kembali', $bulan)
            ->orderByDesc('tanggal_kembali')->orderByDesc('id_pengembalian')->get();

        return [
            'kolom' => ['No', 'Tanggal kembali', 'Anggota', 'Judul buku', 'Jatuh tempo', 'Hari terlambat', 'Kondisi', 'Denda'],
            'baris' => $kembali->values()->map(fn ($p, $i) => [
                $i + 1, tgl($p->tanggal_kembali), $p->detail->peminjaman->keanggotaan->anggota->nama,
                $p->detail->eksemplar->buku->judul, tgl($p->detail->tanggal_jatuh_tempo),
                $p->hari_terlambat, $p->kondisi_kembali, rupiah($p->denda->sum('jumlah_denda')),
            ])->all(),
            'ringkasan' => [
                'Buku dikembalikan' => $kembali->count(),
                'Terlambat' => $kembali->where('hari_terlambat', '>', 0)->count(),
            ],
        ];
    }

    private function laporanDenda(int $bulan, int $tahun): array
    {
        $denda = Denda::with(['pengembalian.detail.eksemplar.buku', 'pengembalian.detail.peminjaman.keanggotaan.anggota'])
            ->whereHas('pengembalian', fn ($q) => $q->whereYear('tanggal_kembali', $tahun)->whereMonth('tanggal_kembali', $bulan))
            ->orderByDesc('id_denda')->get();

        return [
            'kolom' => ['No', 'Tanggal kembali', 'Anggota', 'Judul buku', 'Jenis denda', 'Jumlah', 'Status', 'Tanggal bayar'],
            'baris' => $denda->values()->map(fn ($d, $i) => [
                $i + 1, tgl($d->pengembalian->tanggal_kembali), $d->pengembalian->detail->peminjaman->keanggotaan->anggota->nama,
                $d->pengembalian->detail->eksemplar->buku->judul, $d->jenis_denda, rupiah($d->jumlah_denda),
                $d->status_bayar, tgl($d->tanggal_bayar),
            ])->all(),
            'ringkasan' => [
                'Total denda' => rupiah($denda->sum('jumlah_denda')),
                'Sudah dibayar' => rupiah($denda->where('status_bayar', 'Dibayar')->sum('jumlah_denda')),
                'Belum dibayar' => rupiah($denda->where('status_bayar', 'Belum Dibayar')->sum('jumlah_denda')),
            ],
        ];
    }
}
