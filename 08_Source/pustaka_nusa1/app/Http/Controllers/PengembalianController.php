<?php

namespace App\Http\Controllers;

use App\Models\AuditLog;
use App\Models\DetailPeminjaman;
use App\Models\Eksemplar;
use App\Models\Pengembalian;
use App\Services\SirkulasiException;
use App\Services\SirkulasiService;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class PengembalianController extends Controller
{
    public function index(Request $request)
    {
        $tab = $request->query('tab') === 'riwayat' ? 'riwayat' : 'aktif';
        $kata = $request->query('q');

        $cariDetail = fn ($q) => $q->whereHas('peminjaman.keanggotaan.anggota', fn ($a) => $a->where('nama', 'like', "%{$kata}%")->orWhere('nis', 'like', "%{$kata}%"))
            ->orWhereHas('eksemplar', fn ($e) => $e->where('kode_barcode', 'like', "%{$kata}%")->orWhereHas('buku', fn ($b) => $b->where('judul', 'like', "%{$kata}%")));

        if ($tab === 'aktif') {
            $baris = DetailPeminjaman::aktif()
                ->with(['aturan', 'eksemplar.buku', 'peminjaman.keanggotaan.anggota', 'peminjaman.keanggotaan.kelas'])
                ->when($request->boolean('terlambat'), fn ($q) => $q->whereDate('tanggal_jatuh_tempo', '<', today()))
                ->when($kata, fn ($q) => $q->where(fn ($w) => $cariDetail($w)))
                ->orderBy('tanggal_jatuh_tempo')
                ->paginate(15)->withQueryString();
        } else {
            $baris = Pengembalian::with(['denda', 'detail.eksemplar.buku', 'detail.peminjaman.keanggotaan.anggota'])
                ->when($kata, fn ($q) => $q->whereHas('detail', fn ($d) => $cariDetail($d)))
                ->orderByDesc('tanggal_kembali')->orderByDesc('id_pengembalian')
                ->paginate(15)->withQueryString();
        }

        return view('pengembalian.index', [
            'tab' => $tab,
            'baris' => $baris,
            'jumlahAktif' => DetailPeminjaman::aktif()->count(),
            'jumlahTerlambat' => DetailPeminjaman::aktif()->whereDate('tanggal_jatuh_tempo', '<', today())->count(),
            'jumlahRiwayat' => Pengembalian::count(),
        ]);
    }

    public function store(Request $request, SirkulasiService $sirkulasi)
    {
        $data = $request->validate([
            'id_detail_peminjaman' => ['required', 'exists:detail_peminjaman,id_detail_peminjaman'],
            'kondisi_kembali' => ['required', Rule::in(Eksemplar::KONDISI)],
        ]);

        try {
            $pengembalian = $sirkulasi->kembalikan(
                DetailPeminjaman::findOrFail($data['id_detail_peminjaman']),
                $request->user(),
                $data['kondisi_kembali']
            );
        } catch (SirkulasiException $e) {
            return back()->with('galat', $e->getMessage());
        }

        AuditLog::catat('tambah', 'pengembalian', $pengembalian->id_pengembalian, 'Pengembalian eksemplar #'.$data['id_detail_peminjaman']);

        $total = $pengembalian->denda->sum('jumlah_denda');
        $pesan = 'Pengembalian dicatat.'.($total > 0 ? ' Denda otomatis: '.rupiah($total).'.' : ' Tidak ada denda.');

        return back()->with('sukses', $pesan);
    }
}
