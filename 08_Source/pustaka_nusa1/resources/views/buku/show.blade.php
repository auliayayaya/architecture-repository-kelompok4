@extends('layouts.app')
@section('title', $buku->judul)
@section('content')
@php
    $tersedia = $eksemplar->where('status', 'Tersedia')->count();
@endphp
<x-page-head :title="$buku->judul" :subtitle="$buku->namaPengarang(' | ').' · '.$buku->penerbit->nama_penerbit">
    <a class="btn btn-ghost" href="{{ route('buku.index') }}">Kembali</a>
    <a class="btn" href="{{ route('buku.edit', $buku) }}"><x-icon name="edit" :size="16" /> Ubah buku</a>
</x-page-head>
<section class="card detail">
    <x-cover :buku="$buku" :besar="true" />
    <div>
        <p style="margin:0;max-width:70ch">{{ $buku->sinopsis ?: 'Sinopsis belum diisi.' }}</p>
        <div class="stok"><div><b>{{ $tersedia }}</b>Tersedia</div><div><b>{{ $eksemplar->count() }}</b>Total eksemplar</div></div>
        <dl class="meta">
            <dt>Kategori</dt><dd>{{ $buku->kategori->nama_kategori }} ({{ $buku->kategori->kode_klasifikasi ?: '-' }})</dd>
            <dt>Jenis koleksi</dt><dd>{{ $buku->jenisKoleksi->nama_jenis }} @unless ($buku->jenisKoleksi->dapat_dipinjam)<span class="badge muted">Baca di tempat</span>@endunless</dd>
            <dt>ISBN</dt><dd>{{ $buku->isbn ?: '-' }}</dd>
            <dt>Tahun / halaman</dt><dd>{{ $buku->tahun_terbit ?? '-' }} / {{ $buku->jumlah_halaman ?? '-' }}</dd>
            <dt>Bahasa</dt><dd>{{ $buku->bahasa }}</dd>
            <dt>Nomor panggil</dt><dd>{{ $buku->nomor_panggil ?: '-' }}</dd>
        </dl>
    </div>
</section>

<section class="card" style="margin-top:18px">
    <div class="panel-title"><h2>Eksemplar ({{ $eksemplar->count() }})</h2></div>
    <form method="POST" action="{{ route('eksemplar.store') }}" class="filter" style="align-items:flex-end">
        @csrf
        <input type="hidden" name="id_buku" value="{{ $buku->id_buku }}"><input type="hidden" name="dari_buku" value="1">
        <div class="field" style="width:110px"><label for="jumlah">Jumlah</label><input id="jumlah" class="input" type="number" name="jumlah" value="1" min="1" max="50" required></div>
        <div class="field" style="width:170px"><label for="kondisi">Kondisi</label><select id="kondisi" class="input" name="kondisi"><option>Baik</option><option>Rusak Ringan</option><option>Rusak Berat</option></select></div>
        <div class="field" style="width:150px"><label for="rak">Rak</label><input id="rak" class="input" type="text" name="rak" placeholder="Rak A"></div>
        <button class="btn btn-accent" type="submit"><x-icon name="plus" :size="16" /> Tambah eksemplar</button>
    </form>
    <div class="tabel-wrap"><table class="tabel">
        <thead><tr><th>Kode barcode</th><th>Kondisi</th><th>Status</th><th>Aksi</th></tr></thead>
        <tbody>
        @forelse ($eksemplar as $e)
            <tr>
                <td class="strong">{{ $e->kode_barcode }}</td>
                <td>{{ $e->kondisi }}</td>
                <td><span class="badge {{ ['Tersedia' => 'ok', 'Dipinjam' => 'info', 'Dalam Perbaikan' => 'warn', 'Hilang' => 'danger'][$e->status] }}">{{ $e->status }}</span></td>
                <dt>Rak</dt><dd>{{ $buku->kategori->rak ?: '-' }}</dd>
                <td><div class="aksi"><a class="btn btn-ghost btn-sm" href="{{ route('eksemplar.edit', $e) }}"><x-icon name="edit" :size="14" /> Ubah</a><x-hapus :action="route('eksemplar.destroy', $e)" :pesan="'Hapus eksemplar '.$e->kode_barcode.'?'" /></div></td>
            </tr>
        @empty
            <tr><td colspan="5" class="kosong"><strong>Belum ada eksemplar</strong>Tambahkan salinan fisik agar buku ini bisa dipinjam.</td></tr>
        @endforelse
        </tbody></table></div>
</section>
@endsection
