<?php

namespace App\Http\Controllers;

use App\Models\AuditLog;
use App\Models\Buku;
use App\Models\JenisKoleksi;
use App\Models\Kategori;
use App\Models\Penerbit;
use App\Models\Pengarang;
use Illuminate\Database\QueryException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\ValidationException;

class BukuController extends Controller
{
    public function index(Request $request)
    {
        $buku = Buku::with(['kategori', 'penerbit', 'pengarang'])
            ->denganStok()
            ->cari($request->query('q'))
            ->when($request->query('kategori'), fn ($q, $id) => $q->where('id_kategori', $id))
            ->orderBy('judul')
            ->paginate(15)->withQueryString();

        return view('buku.index', [
            'buku' => $buku,
            'kategori' => Kategori::orderBy('nama_kategori')->get(),
        ]);
    }

    public function create()
    {
        return view('buku.form', $this->dataForm(new Buku(['bahasa' => 'Indonesia', 'tahun_terbit' => now()->year])));
    }

    public function store(Request $request)
    {
        $data = $request->validate($this->aturan());
        $penulis = $this->daftarPenulis($data['pengarang'] ?? []);

        $buku = DB::transaction(function () use ($request, $data, $penulis) {
            $buku = Buku::create($this->kolomBuku($request, $data, $penulis));
            $this->sinkronPengarang($buku, $penulis);

            return $buku;
        });

        AuditLog::catat('tambah', 'buku', $buku->id_buku, 'Menambah buku '.$buku->judul);

        return redirect()->route('buku.show', $buku)
            ->with('sukses', 'Buku tersimpan. Tambahkan eksemplar (salinan fisik) supaya buku bisa dipinjam.');
    }

    public function show(Buku $buku)
    {
        $buku->load(['kategori', 'penerbit', 'jenisKoleksi', 'pengarang']);

        return view('buku.show', [
            'buku' => $buku,
            'eksemplar' => $buku->eksemplar()->orderBy('kode_barcode')->get(),
        ]);
    }

    public function edit(Buku $buku)
    {
        return view('buku.form', $this->dataForm($buku->load('pengarang')));
    }

    public function update(Request $request, Buku $buku)
    {
        $data = $request->validate($this->aturan());
        $penulis = $this->daftarPenulis($data['pengarang'] ?? []);
        $coverLama = $buku->cover;

        DB::transaction(function () use ($request, $data, $penulis, $buku) {
            $kolom = $this->kolomBuku($request, $data, $penulis, $buku);
            $buku->update($kolom);
            $this->sinkronPengarang($buku, $penulis);
        });

        if ($coverLama && $coverLama !== $buku->cover && ! str_starts_with($coverLama, 'http')) {
            Storage::disk('public')->delete($coverLama);
        }

        AuditLog::catat('ubah', 'buku', $buku->id_buku, 'Mengubah buku '.$buku->judul);

        return redirect()->route('buku.show', $buku)->with('sukses', 'Data buku berhasil diperbarui.');
    }

    public function destroy(Buku $buku)
    {
        try {
            $buku->delete();
        } catch (QueryException) {
            return back()->with('galat', 'Buku ini punya eksemplar yang pernah dipinjam, jadi tidak bisa dihapus.');
        }

        if ($buku->cover && ! str_starts_with($buku->cover, 'http')) {
            Storage::disk('public')->delete($buku->cover);
        }
        AuditLog::catat('hapus', 'buku', $buku->id_buku, 'Menghapus buku '.$buku->judul);

        return redirect()->route('buku.index')->with('sukses', 'Buku berhasil dihapus.');
    }

    private function aturan(): array
    {
        return [
            'judul' => ['required', 'string', 'max:255'],
            'isbn' => ['nullable', 'string', 'max:20'],
            'nomor_panggil' => ['nullable', 'string', 'max:40'],
            'id_kategori' => ['required', 'exists:kategori,id_kategori'],
            'id_penerbit' => ['required', 'exists:penerbit,id_penerbit'],
            'id_jenis_koleksi' => ['required', 'exists:jenis_koleksi,id_jenis_koleksi'],
            'tahun_terbit' => ['nullable', 'integer', 'min:1900', 'max:'.(now()->year + 1)],
            'jumlah_halaman' => ['nullable', 'integer', 'min:1', 'max:5000'],
            'bahasa' => ['required', 'string', 'max:40'],
            'cover' => ['nullable', 'image', 'max:2048'],
            'cover_url' => ['nullable', 'url', 'max:500'],
            'sinopsis' => ['nullable', 'string', 'max:3000'],
            'pengarang' => ['required', 'array'],
            'pengarang.*' => ['nullable', 'string', 'max:150'],
        ];
    }

    private function dataForm(Buku $buku): array
    {
        return [
            'buku' => $buku,
            'kategori' => Kategori::orderBy('nama_kategori')->get(),
            'penerbit' => Penerbit::orderBy('nama_penerbit')->get(),
            'jenis' => JenisKoleksi::orderBy('nama_jenis')->get(),
            'daftarPengarang' => Pengarang::orderBy('nama_pengarang')->pluck('nama_pengarang'),
            'penulisTerisi' => old('pengarang', $buku->exists ? $buku->pengarang->pluck('nama_pengarang')->all() : ['']),
        ];
    }

    /** Bersihkan daftar pengarang: trim, buang kosong dan duplikat; minimal satu. */
    private function daftarPenulis(array $nama): array
    {
        $bersih = [];
        foreach ($nama as $n) {
            $n = trim((string) $n);
            if ($n !== '' && ! in_array(mb_strtolower($n), array_map('mb_strtolower', $bersih), true)) {
                $bersih[] = $n;
            }
        }

        if ($bersih === []) {
            throw ValidationException::withMessages(['pengarang' => 'Isi minimal satu nama pengarang.']);
        }

        return $bersih;
    }

    private function sinkronPengarang(Buku $buku, array $penulis): void
    {
        $sync = [];
        foreach ($penulis as $i => $nama) {
            $p = Pengarang::firstOrCreate(['nama_pengarang' => $nama]);
            $sync[$p->id_pengarang] = ['urutan' => $i + 1];
        }
        $buku->pengarang()->sync($sync);
    }

    private function kolomBuku(Request $request, array $data, array $penulis, ?Buku $buku = null): array
    {
        $kolom = collect($data)->only([
            'judul', 'isbn', 'nomor_panggil', 'id_kategori', 'id_penerbit', 'id_jenis_koleksi',
            'tahun_terbit', 'jumlah_halaman', 'bahasa', 'sinopsis',
        ])->all();

        if (empty($kolom['nomor_panggil'])) {
            $ddc = Kategori::where('id_kategori', $kolom['id_kategori'])->value('kode_klasifikasi') ?: '000';
            $huruf = strtoupper(substr(preg_replace('/[^A-Za-z]/', '', $penulis[0]), 0, 3));
            $kolom['nomor_panggil'] = trim($ddc.' '.$huruf);
        }

        if ($request->hasFile('cover')) {
            $kolom['cover'] = $request->file('cover')->store('cover-buku', 'public');
        } elseif (! empty($data['cover_url'])) {
            $kolom['cover'] = $data['cover_url'];
        } elseif ($buku) {
            $kolom['cover'] = $buku->cover;
        }

        return $kolom;
    }
}
