<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

/** Riwayat peminjaman milik siswa yang sedang login. */
class RiwayatController extends Controller
{
    public function index(Request $request)
    {
        $anggota = $request->user()->anggota;

        $riwayat = $anggota
            ? $anggota->queryDetailPeminjaman()
                ->with(['aturan', 'eksemplar.buku', 'peminjaman', 'pengembalian.denda'])
                ->orderByDesc('id_detail_peminjaman')
                ->paginate(15)
            : null;

        return view('riwayat.index', compact('anggota', 'riwayat'));
    }
}
