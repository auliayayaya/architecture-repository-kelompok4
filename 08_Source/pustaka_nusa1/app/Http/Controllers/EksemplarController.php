<?php

namespace App\Http\Controllers;

use App\Models\AuditLog;
use App\Models\Buku;
use App\Models\Eksemplar;
use Illuminate\Database\QueryException;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/** Salinan fisik buku. Stok buku dihitung dari tabel ini. */
class EksemplarController extends Controller
{
    public function index(Request $request)
    {
        $eksemplar = Eksemplar::with('buku')
            ->when($request->query('q'), fn ($q, $k) => $q->where(
                fn ($w) => $w->where('kode_barcode', 'like', "%{$k}%")->orWhereHas('buku', fn ($b) => $b->where('judul', 'like', "%{$k}%"))
            ))
            ->when($request->query('status'), fn ($q, $s) => $q->where('status', $s))
            ->orderBy('kode_barcode')
            ->paginate(20)->withQueryString();

        return view('eksemplar.index', compact('eksemplar'));
    }

    public function create(Request $request)
    {
        return view('eksemplar.form', [
            'eksemplar' => new Eksemplar(['kondisi' => 'Baik', 'status' => 'Tersedia', 'id_buku' => $request->query('buku')]),
            'daftarBuku' => Buku::orderBy('judul')->get(['id_buku', 'judul']),
            'dariBuku' => $request->query('buku'),
        ]);
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'id_buku' => ['required', 'exists:buku,id_buku'],
            'jumlah' => ['required', 'integer', 'min:1', 'max:50'],
            'kode_barcode' => ['nullable', 'string', 'max:30', 'unique:eksemplar,kode_barcode'],
            'kondisi' => ['required', Rule::in(['Baik', 'Rusak Ringan', 'Rusak Berat'])],
            'rak' => ['nullable', 'string', 'max:30'],
        ]);

        for ($i = 0; $i < $data['jumlah']; $i++) {
            $kode = ($data['jumlah'] == 1 && ! empty($data['kode_barcode']))
                ? $data['kode_barcode']
                : Eksemplar::barcodeBerikutnya((int) $data['id_buku']);

            Eksemplar::create([
                'id_buku' => $data['id_buku'],
                'kode_barcode' => $kode,
                'kondisi' => $data['kondisi'],
                'status' => $data['kondisi'] === 'Rusak Berat' ? 'Dalam Perbaikan' : 'Tersedia',
                'rak' => $data['rak'] ?? null,
            ]);
        }

        AuditLog::catat('tambah', 'eksemplar', $data['id_buku'], "Menambah {$data['jumlah']} eksemplar");

        $tujuan = $request->boolean('dari_buku')
            ? redirect()->route('buku.show', $data['id_buku'])
            : redirect()->route('eksemplar.index');

        return $tujuan->with('sukses', $data['jumlah'].' eksemplar berhasil ditambahkan.');
    }

    public function edit(Eksemplar $eksemplar)
    {
        return view('eksemplar.form', [
            'eksemplar' => $eksemplar->load('buku'),
            'daftarBuku' => collect(),
            'dariBuku' => null,
        ]);
    }

    public function update(Request $request, Eksemplar $eksemplar)
    {
        $terkunci = $eksemplar->status === 'Dipinjam'; // field dinonaktifkan di form, tidak ikut terkirim
        $data = $request->validate([
            'kode_barcode' => ['required', 'string', 'max:30', Rule::unique('eksemplar', 'kode_barcode')->ignore($eksemplar->id_eksemplar, 'id_eksemplar')],
            'kondisi' => [$terkunci ? 'nullable' : 'required', Rule::in(Eksemplar::KONDISI)],
            'status' => [$terkunci ? 'nullable' : 'required', Rule::in(['Tersedia', 'Dalam Perbaikan', 'Hilang', 'Dipinjam'])],
            'rak' => ['nullable', 'string', 'max:30'],
        ]);

        // Status eksemplar yang sedang dipinjam hanya berubah lewat menu Pengembalian.
        if ($terkunci) {
            $data['status'] = 'Dipinjam';
            $data['kondisi'] = $eksemplar->kondisi;
        } elseif ($data['status'] === 'Dipinjam') {
            $data['status'] = $eksemplar->status;
        }

        $eksemplar->update($data);
        AuditLog::catat('ubah', 'eksemplar', $eksemplar->id_eksemplar, 'Mengubah eksemplar '.$eksemplar->kode_barcode);

        return redirect()->route('buku.show', $eksemplar->id_buku)->with('sukses', 'Eksemplar berhasil diperbarui.');
    }

    public function destroy(Eksemplar $eksemplar)
    {
        try {
            $eksemplar->delete();
        } catch (QueryException) {
            return back()->with('galat', 'Eksemplar ini punya riwayat peminjaman, jadi tidak bisa dihapus. Ubah statusnya menjadi Hilang atau Dalam Perbaikan.');
        }

        AuditLog::catat('hapus', 'eksemplar', $eksemplar->id_eksemplar, 'Menghapus eksemplar '.$eksemplar->kode_barcode);

        return back()->with('sukses', 'Eksemplar berhasil dihapus.');
    }
}
