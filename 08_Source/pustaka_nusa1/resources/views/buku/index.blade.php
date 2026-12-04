@extends('layouts.app')
@section('title', 'Data Buku')
@section('content')
<x-page-head title="Data Buku" subtitle="Data bibliografi per judul. Stok dihitung dari jumlah eksemplar (salinan fisik).">
    <a class="btn btn-accent" href="{{ route('buku.create') }}"><x-icon name="plus" :size="16" /> Tambah buku</a>
</x-page-head>
<section class="card">
    <form class="filter" method="GET">
        <input class="input" type="search" name="q" value="{{ request('q') }}" placeholder="Cari judul, ISBN, pengarang, penerbit" aria-label="Cari">
        <select class="input" name="kategori" aria-label="Kategori"><option value="">Semua kategori</option>@foreach ($kategori as $k)<option value="{{ $k->id_kategori }}" @selected(request('kategori') == $k->id_kategori)>{{ $k->nama_kategori }}</option>@endforeach</select>
        <button class="btn btn-ghost" type="submit">Terapkan</button>
    </form>
    <div class="tabel-wrap"><table class="tabel">
        <thead><tr><th>Judul Buku</th><th>Pengarang</th><th>Penerbit</th><th>Tahun</th><th>Eksemplar</th><th>Aksi</th></tr></thead>
        <tbody>
        @forelse ($buku as $b)
            <tr>
                <td class="kiri"><div class="buku-cell"><x-cover :buku="$b" /><div><a class="judul" href="{{ route('buku.show', $b) }}">{{ $b->judul }}</a><span class="kecil">{{ $b->kategori->nama_kategori }} · {{ $b->nomor_panggil }}</span></div></div></td>
                <td>{{ $b->namaPengarang(' | ') }}</td>
                <td>{{ $b->penerbit->nama_penerbit }}</td>
                <td>{{ $b->tahun_terbit ?? '-' }}</td>
                <td><span class="badge {{ $b->jumlah_tersedia > 0 ? 'ok' : 'warn' }}">{{ $b->jumlah_tersedia }}/{{ $b->jumlah_eksemplar }} tersedia</span></td>
                <td><div class="aksi"><a class="btn btn-ghost btn-sm" href="{{ route('buku.show', $b) }}">Kelola</a><a class="btn btn-ghost btn-sm" href="{{ route('buku.edit', $b) }}"><x-icon name="edit" :size="14" /> Ubah</a><x-hapus :action="route('buku.destroy', $b)" :pesan="'Hapus buku '.$b->judul.' beserta semua eksemplarnya?'" /></div></td>
            </tr>
        @empty
            <tr><td colspan="6" class="kosong"><strong>Buku tidak ditemukan</strong></td></tr>
        @endforelse
        </tbody></table></div>
    {{ $buku->links() }}
</section>
@endsection
