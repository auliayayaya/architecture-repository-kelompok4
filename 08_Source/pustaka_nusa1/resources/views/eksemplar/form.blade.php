@extends('layouts.app')
@section('title', $eksemplar->exists ? 'Ubah eksemplar' : 'Tambah eksemplar')
@section('content')
@php $dipinjam = $eksemplar->exists && $eksemplar->status === 'Dipinjam'; @endphp
<x-page-head :title="$eksemplar->exists ? 'Ubah eksemplar '.$eksemplar->kode_barcode : 'Tambah eksemplar'" :subtitle="$eksemplar->exists ? $eksemplar->buku->judul : 'Kode barcode dibuat otomatis. Isi jumlah untuk menambah beberapa salinan sekaligus.'" />
<form method="POST" class="card card-pad" action="{{ $eksemplar->exists ? route('eksemplar.update', $eksemplar) : route('eksemplar.store') }}">
    @csrf @if ($eksemplar->exists) @method('PUT') @endif
    <div class="form-grid">
        @unless ($eksemplar->exists)
            <x-select-field name="id_buku" label="Buku" class="penuh" required kosong="Pilih buku" :value="old('id_buku', $eksemplar->id_buku)" :options="$daftarBuku->pluck('judul', 'id_buku')->all()" />
            <x-field name="jumlah" label="Jumlah salinan" type="number" :value="old('jumlah', 1)" min="1" max="50" required />
            <x-field name="kode_barcode" label="Kode barcode (opsional)" :value="old('kode_barcode')" hint="Hanya dipakai jika jumlah salinan = 1." />
        @else
            <x-field name="kode_barcode" label="Kode barcode" :value="old('kode_barcode', $eksemplar->kode_barcode)" required />
            <x-select-field name="status" label="Status" required :disabled="$dipinjam" :value="old('status', $eksemplar->status)" :options="array_combine(['Tersedia', 'Dalam Perbaikan', 'Hilang', 'Dipinjam'], ['Tersedia', 'Dalam Perbaikan', 'Hilang', 'Dipinjam'])" :hint="$dipinjam ? 'Sedang dipinjam; status berubah lewat menu Pengembalian.' : null" />
        @endunless
        <x-select-field name="kondisi" label="Kondisi" required :disabled="$dipinjam" :value="old('kondisi', $eksemplar->kondisi)" :options="$eksemplar->exists ? array_combine(\App\Models\Eksemplar::KONDISI, \App\Models\Eksemplar::KONDISI) : ['Baik' => 'Baik', 'Rusak Ringan' => 'Rusak Ringan', 'Rusak Berat' => 'Rusak Berat']" />
        <x-field name="rak" label="Rak" :value="old('rak', $eksemplar->rak)" />
    </div>
    <div class="form-actions form-aksi"><button class="btn btn-accent" type="submit">Simpan</button><a class="btn btn-ghost" href="{{ $eksemplar->exists ? route('buku.show', $eksemplar->id_buku) : route('eksemplar.index') }}">Batal</a></div>
</form>
@endsection
