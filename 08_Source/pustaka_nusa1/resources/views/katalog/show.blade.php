@extends('layouts.app')
@section('title', $buku->judul)
@section('content')
<x-page-head :title="$buku->judul" :subtitle="$buku->namaPengarang(' | ')">
    <a class="btn btn-ghost" href="{{ route('katalog.index') }}">Kembali ke katalog</a>
    @if (auth()->user()->isAdmin())<a class="btn" href="{{ route('buku.show', $buku) }}"><x-icon name="edit" :size="16" /> Kelola buku</a>@endif
</x-page-head>
<section class="card detail">
    <x-cover :buku="$buku" :besar="true" />
    <div>
        <p style="margin:0;max-width:70ch">{{ $buku->sinopsis ?: 'Sinopsis belum tersedia.' }}</p>
        <div class="stok">
            <div><b>{{ $buku->jumlah_tersedia }}</b>Tersedia</div>
            <div><b>{{ $buku->jumlah_eksemplar }}</b>Total eksemplar</div>
        </div>
        @unless ($buku->jenisKoleksi->dapat_dipinjam)<p class="info-box" style="margin-top:14px">Koleksi jenis {{ $buku->jenisKoleksi->nama_jenis }} hanya bisa dibaca di perpustakaan.</p>@endunless
        <dl class="meta">
            <dt>Kategori</dt><dd>{{ $buku->kategori->nama_kategori }} ({{ $buku->kategori->kode_klasifikasi }})</dd>
            <dt>Penerbit</dt><dd>{{ $buku->penerbit->nama_penerbit }}</dd>
            <dt>Tahun terbit</dt><dd>{{ $buku->tahun_terbit ?? '-' }}</dd>
            <dt>ISBN</dt><dd>{{ $buku->isbn ?: '-' }}</dd>
            <dt>Halaman</dt><dd>{{ $buku->jumlah_halaman ?? '-' }}</dd>
            <dt>Bahasa</dt><dd>{{ $buku->bahasa }}</dd>
            <dt>Nomor panggil</dt><dd>{{ $buku->nomor_panggil ?: '-' }}</dd>
            <dt>Jenis koleksi</dt><dd>{{ $buku->jenisKoleksi->nama_jenis }}</dd>
        </dl>
    </div>
</section>
@endsection
