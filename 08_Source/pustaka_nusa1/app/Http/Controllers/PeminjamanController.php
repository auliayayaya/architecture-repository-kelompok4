<?php

namespace App\Http\Controllers;

use App\Models\AturanSirkulasi;
use App\Models\AuditLog;
use App\Models\Eksemplar;
use App\Models\Keanggotaan;
use App\Models\Peminjaman;
use App\Services\SirkulasiException;
use App\Services\SirkulasiService;
use Illuminate\Http\Request;

class PeminjamanController extends Controller
{
    public function index(Request $request)
    {
        $peminjaman = Peminjaman::with(['keanggotaan.anggota', 'keanggotaan.kelas', 'petugas', 'detail.eksemplar.buku', 'detail.pengembalian'])
            ->when($request->query('q'), fn ($q, $k) => $q->where(
                fn ($w) => $w->where('kode_peminjaman', 'like', "%{$k}%")
                    ->orWhereHas('keanggotaan.anggota', fn ($a) => $a->where('nama', 'like', "%{$k}%")->orWhere('nis', 'like', "%{$k}%"))
                    ->orWhereHas('detail.eksemplar.buku', fn ($b) => $b->where('judul', 'like', "%{$k}%"))
            ))
            ->orderByDesc('tanggal_pinjam')->orderByDesc('id_peminjaman')
            ->paginate(15)->withQueryString();

        return view('peminjaman.index', compact('peminjaman'));
    }

    public function create()
    {
        return view('peminjaman.create', [
            'anggota' => Keanggotaan::with(['anggota', 'kelas'])
                ->where('status', 'Aktif')
                ->whereHas('tahunAjaran', fn ($q) => $q->where('aktif', true))
                ->get()
                ->sortBy(fn ($k) => $k->anggota->nama),
            'eksemplar' => Eksemplar::with('buku')
                ->where('status', 'Tersedia')
                ->whereHas('buku.jenisKoleksi', fn ($q) => $q->where('dapat_dipinjam', true))
                ->orderBy('kode_barcode')
                ->limit(1000)->get(),
            'aturan' => AturanSirkulasi::berlaku(),
        ]);
    }

    public function store(Request $request, SirkulasiService $sirkulasi)
    {
        $data = $request->validate([
            'id_keanggotaan' => ['required', 'exists:keanggotaan,id_keanggotaan'],
            'kode' => ['required', 'array', 'min:1'],
            'kode.*' => ['nullable', 'string', 'max:30'],
            'catatan' => ['nullable', 'string', 'max:255'],
        ], [
            'id_keanggotaan.required' => 'Pilih anggota peminjam.',
            'kode.required' => 'Isi minimal satu kode eksemplar.',
        ]);

        try {
            $peminjaman = $sirkulasi->pinjam(
                Keanggotaan::findOrFail($data['id_keanggotaan']),
                $data['kode'],
                $request->user(),
                null,
                $data['catatan'] ?? null
            );
        } catch (SirkulasiException $e) {
            return back()->withInput()->with('galat', $e->getMessage());
        }

        AuditLog::catat('tambah', 'peminjaman', $peminjaman->id_peminjaman, 'Peminjaman '.$peminjaman->kode_peminjaman);

        return redirect()->route('peminjaman.show', $peminjaman)->with('sukses', 'Peminjaman berhasil dicatat.');
    }

    public function show(Peminjaman $peminjaman)
    {
        $peminjaman->load([
            'keanggotaan.anggota', 'keanggotaan.kelas', 'keanggotaan.tahunAjaran', 'petugas',
            'detail.aturan', 'detail.eksemplar.buku', 'detail.pengembalian.denda',
        ]);

        return view('peminjaman.show', compact('peminjaman'));
    }
}
