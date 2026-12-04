<?php

namespace App\Http\Controllers;

use App\Models\AuditLog;
use App\Models\Denda;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/** Denda dibuat otomatis saat pengembalian; di sini hanya daftar dan pembayaran. */
class DendaController extends Controller
{
    public function index(Request $request)
    {
        $relasi = ['pengembalian.detail.eksemplar.buku', 'pengembalian.detail.peminjaman.keanggotaan.anggota', 'penerima'];

        $denda = Denda::with($relasi)
            ->when($request->query('status'), fn ($q, $s) => $q->where('status_bayar', $s))
            ->when($request->query('q'), fn ($q, $k) => $q->whereHas(
                'pengembalian.detail.peminjaman.keanggotaan.anggota',
                fn ($a) => $a->where('nama', 'like', "%{$k}%")->orWhere('nis', 'like', "%{$k}%")
            ))
            ->orderByDesc('id_denda')
            ->paginate(15)->withQueryString();

        return view('denda.index', [
            'denda' => $denda,
            'total' => (int) Denda::sum('jumlah_denda'),
            'belum' => (int) Denda::where('status_bayar', 'Belum Dibayar')->sum('jumlah_denda'),
            'lunas' => (int) Denda::where('status_bayar', 'Dibayar')->sum('jumlah_denda'),
        ]);
    }

    public function edit(Denda $denda)
    {
        $denda->load(['pengembalian.detail.eksemplar.buku', 'pengembalian.detail.peminjaman.keanggotaan.anggota', 'penerima']);

        return view('denda.edit', compact('denda'));
    }

    public function update(Request $request, Denda $denda)
    {
        $data = $request->validate([
            'status_bayar' => ['required', Rule::in(['Belum Dibayar', 'Dibayar'])],
            'tanggal_bayar' => ['nullable', 'date'],
            'keterangan' => ['nullable', 'string', 'max:255'],
        ]);

        if ($data['status_bayar'] === 'Dibayar') {
            $data['tanggal_bayar'] = $data['tanggal_bayar'] ?? today()->toDateString();
            $data['id_user'] = $request->user()->id;
        } else {
            $data['tanggal_bayar'] = null;
            $data['id_user'] = null;
        }

        $denda->update($data);
        AuditLog::catat('ubah', 'denda', $denda->id_denda, 'Status denda: '.$data['status_bayar']);

        return redirect()->route('denda.index')->with('sukses', 'Status pembayaran denda diperbarui.');
    }
}
