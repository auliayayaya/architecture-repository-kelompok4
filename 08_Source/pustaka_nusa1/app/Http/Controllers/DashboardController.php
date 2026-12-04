<?php

namespace App\Http\Controllers;

use App\Models\Anggota;
use App\Models\Buku;
use App\Models\Denda;
use App\Models\DetailPeminjaman;
use App\Models\Eksemplar;
use App\Models\Kategori;
use App\Models\Peminjaman;
use App\Models\Pengembalian;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function __invoke(Request $request)
    {
        $user = $request->user();

        if ($user->isSiswa()) {
            return $this->siswa($user);
        }

        $aktif = DetailPeminjaman::aktif();

        return view('dashboard.staf', [
            'statistik' => [
                'buku' => Buku::count(),
                'eksemplar' => Eksemplar::count(),
                'anggota' => Anggota::count(),
                'kategori' => Kategori::count(),
                'pinjamanAktif' => (clone $aktif)->count(),
                'pengembalian' => Pengembalian::count(),
                'terlambat' => DetailPeminjaman::aktif()->whereDate('tanggal_jatuh_tempo', '<', today())->count(),
                'totalDenda' => (int) Denda::sum('jumlah_denda'),
                'dendaBelum' => (int) Denda::where('status_bayar', 'Belum Dibayar')->sum('jumlah_denda'),
            ],
            'terlambat' => DetailPeminjaman::aktif()
                ->whereDate('tanggal_jatuh_tempo', '<', today())
                ->with(['aturan', 'eksemplar.buku', 'peminjaman.keanggotaan.anggota'])
                ->orderBy('tanggal_jatuh_tempo')
                ->limit(6)
                ->get(),
            'terbaru' => Peminjaman::with(['keanggotaan.anggota', 'detail.eksemplar.buku'])
                ->orderByDesc('tanggal_pinjam')
                ->orderByDesc('id_peminjaman')
                ->limit(6)
                ->get(),
        ]);
    }

    private function siswa($user)
    {
        $anggota = $user->anggota;

        if (! $anggota) {
            return view('dashboard.siswa', ['anggota' => null, 'aktif' => collect(), 'dendaBelum' => 0, 'totalRiwayat' => 0, 'keanggotaan' => null]);
        }

        return view('dashboard.siswa', [
            'anggota' => $anggota,
            'keanggotaan' => $anggota->keanggotaanAktif()->with(['kelas', 'tahunAjaran'])->first(),
            'aktif' => $anggota->queryDetailPeminjaman()->aktif()
                ->with(['aturan', 'eksemplar.buku.pengarang'])->orderBy('tanggal_jatuh_tempo')->get(),
            'dendaBelum' => (int) $anggota->queryDenda()->where('status_bayar', 'Belum Dibayar')->sum('jumlah_denda'),
            'totalRiwayat' => $anggota->queryDetailPeminjaman()->count(),
        ]);
    }
}
