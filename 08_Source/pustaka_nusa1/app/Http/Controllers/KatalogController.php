<?php

namespace App\Http\Controllers;

use App\Models\Buku;
use App\Models\Kategori;
use Illuminate\Http\Request;

/** Informasi Buku: katalog yang bisa dilihat semua peran. */
class KatalogController extends Controller
{
    public function index(Request $request)
    {
        $buku = Buku::with(['pengarang', 'penerbit', 'kategori'])
            ->denganStok()
            ->cari($request->query('q'))
            ->when($request->query('kategori'), fn ($q, $id) => $q->where('id_kategori', $id))
            ->orderBy('judul')
            ->paginate(10)
            ->withQueryString();

        return view('katalog.index', [
            'buku' => $buku,
            'kategori' => Kategori::orderBy('nama_kategori')->get(),
            'total' => Buku::count(),
        ]);
    }

    public function show(Buku $buku)
    {
        $buku->load(['pengarang', 'penerbit', 'kategori', 'jenisKoleksi'])->loadCount([
            'eksemplar as jumlah_eksemplar',
            'eksemplar as jumlah_tersedia' => fn ($q) => $q->where('status', 'Tersedia'),
        ]);

        return view('katalog.show', compact('buku'));
    }
}
