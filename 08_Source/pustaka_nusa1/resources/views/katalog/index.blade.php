@extends('layouts.app')
@section('title', 'Informasi Buku')
@section('content')
<section class="hero hero-biru-tua">
    <span class="chip">INFORMASI BUKU</span>
    <h1>Koleksi perpustakaan untuk siswa</h1>
    <p style="max-width:56ch">Jelajahi koleksi buku dan temukan dengan cepat melalui pencarian berdasarkan judul, pengarang, penerbit, atau sinopsis.</p>
    <div class="total"><small>TOTAL KOLEKSI</small><b>{{ $total }}</b><small>{{ $buku->count() }} buku tampil pada halaman ini.</small></div>
    <form method="GET" action="{{ route('katalog.index') }}" class="cari-bar">
        <input class="input" type="search" name="q" value="{{ request('q') }}" placeholder="Cari judul, pengarang, penerbit, atau sinopsis…" aria-label="Kata kunci">
        <select class="input" name="kategori" aria-label="Kategori">
            <option value="">Semua Kategori</option>
            @foreach ($kategori as $k)<option value="{{ $k->id_kategori }}" @selected(request('kategori') == $k->id_kategori)>{{ $k->nama_kategori }}</option>@endforeach
        </select>
        <button class="btn btn-accent" type="submit">Cari</button>
    </form>
</section>

<section class="card" style="margin-top:18px">
    <div style="text-align:center;padding:18px 0 14px"><span class="pill-judul">DAFTAR BUKU</span></div>
    <div class="tabel-wrap">
        <table class="tabel">
            <thead><tr><th>Judul Buku</th><th>Pengarang</th><th>Penerbit</th><th>Tahun Terbit</th><th>Stok</th><th>Sinopsis</th></tr></thead>
            <tbody>
            @forelse ($buku as $b)
                <tr>
                    <td class="kiri"><div class="buku-cell"><x-cover :buku="$b" /><div><a class="judul" href="{{ route('katalog.show', $b) }}">{{ $b->judul }}</a><span class="kecil">{{ $b->kategori->nama_kategori }}</span></div></div></td>
                    <td>{{ $b->namaPengarang(' | ') }}</td>
                    <td>{{ $b->penerbit->nama_penerbit }}</td>
                    <td><span class="badge info">{{ $b->tahun_terbit ?? '-' }}</span></td>
                    <td>@if ($b->jumlah_tersedia > 0)<span class="badge ok">{{ $b->jumlah_tersedia }} tersedia</span>@else<span class="badge muted">Habis</span>@endif<span class="kecil">dari {{ $b->jumlah_eksemplar }}</span></td>
                    <td><div class="sinopsis">{{ $b->sinopsis ?: '-' }}</div></td>
                </tr>
            @empty
                <tr><td colspan="6" class="kosong"><strong>Buku tidak ditemukan</strong>Coba kata kunci lain atau pilih Semua Kategori.</td></tr>
            @endforelse
            </tbody>
        </table>
    </div>
    {{ $buku->links() }}
</section>
@endsection
