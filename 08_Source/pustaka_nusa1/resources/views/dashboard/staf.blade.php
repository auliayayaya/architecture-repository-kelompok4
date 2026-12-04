@extends('layouts.app')
@section('title', 'Dashboard')
@section('content')
@php $admin = auth()->user()->isAdmin(); @endphp
<section class="hero">
    <img class="logo" src="{{ asset('images/logo.svg') }}" alt="Logo SMA Negeri 9 Kota Jambi">
    <div>
        <h1>PUSTAKA NUSA</h1>
        <p>Sistem Informasi Perpustakaan SMA Negeri 9 Kota Jambi</p>
        <p>Selamat datang, {{ auth()->user()->name }}. Kelola data perpustakaan dengan mudah dan rapi.</p>
    </div>
    @if ($admin)
        <a class="lonceng" href="{{ route('pengembalian.index', ['terlambat' => 1]) }}" title="Pinjaman terlambat" aria-label="{{ $statistik['terlambat'] }} pinjaman terlambat">
            <x-icon name="bell" :size="24" />
            @if ($statistik['terlambat'] > 0)<span class="badge-n">{{ $statistik['terlambat'] }}</span>@endif
        </a>
    @endif
</section>

<div class="grid grid-stat">
    <a class="stat biru" href="{{ $admin ? route('buku.index') : route('katalog.index') }}">
        <div class="ikon"><x-icon name="book" /></div><div class="angka">{{ $statistik['buku'] }}</div>
        <div class="label">Total Buku <small>({{ $statistik['eksemplar'] }} eksemplar)</small></div>
    </a>
    <a class="stat hijau" href="{{ $admin ? route('anggota.index') : '#' }}">
        <div class="ikon"><x-icon name="users" /></div><div class="angka">{{ $statistik['anggota'] }}</div><div class="label">Total Anggota</div>
    </a>
    <a class="stat ungu" href="{{ $admin ? route('kategori.index') : '#' }}">
        <div class="ikon"><x-icon name="tag" /></div><div class="angka">{{ $statistik['kategori'] }}</div><div class="label">Total Kategori Buku</div>
    </a>
    <a class="stat oranye" href="{{ $admin ? route('pengembalian.index') : route('laporan.show', 'peminjaman') }}">
        <div class="ikon"><x-icon name="swap" /></div><div class="angka">{{ $statistik['pinjamanAktif'] }}</div><div class="label">Peminjaman Aktif</div>
    </a>
    <a class="stat tosca" href="{{ $admin ? route('pengembalian.index', ['tab' => 'riwayat']) : route('laporan.show', 'pengembalian') }}">
        <div class="ikon"><x-icon name="logout" /></div><div class="angka">{{ $statistik['pengembalian'] }}</div><div class="label">Pengembalian Buku</div>
    </a>
    <a class="stat merah" href="{{ $admin ? route('denda.index') : route('laporan.show', 'denda') }}">
        <div class="ikon"><x-icon name="coin" /></div><div class="angka">{{ rupiah($statistik['totalDenda']) }}</div>
        <div class="label">Total Denda <small>({{ rupiah($statistik['dendaBelum']) }} belum dibayar)</small></div>
    </a>
</div>

<div class="grid grid-2" style="margin-top:18px">
    <section class="card">
        <div class="panel-title"><h2>Perlu perhatian: pinjaman terlambat</h2>
            @if ($admin)<a href="{{ route('pengembalian.index', ['terlambat' => 1]) }}">Lihat semua</a>@endif</div>
        <div class="tabel-wrap">
            <table class="tabel">
                <thead><tr><th class="kiri">Peminjam</th><th class="kiri">Buku</th><th>Jatuh tempo</th><th>Denda</th></tr></thead>
                <tbody>
                @forelse ($terlambat as $d)
                    <tr>
                        <td class="kiri strong">{{ $d->peminjaman->keanggotaan->anggota->nama }}</td>
                        <td class="kiri">{{ \Illuminate\Support\Str::limit($d->eksemplar->buku->judul, 38) }}</td>
                        <td>{{ tgl($d->tanggal_jatuh_tempo) }}<span class="kecil">{{ $d->hariTerlambatSekarang() }} hari lewat</span></td>
                        <td>{{ rupiah($d->dendaSekarang()) }}</td>
                    </tr>
                @empty
                    <tr><td colspan="4" class="kosong"><strong>Tidak ada pinjaman terlambat</strong>Semua buku dikembalikan tepat waktu.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
    </section>

    <section class="card">
        <div class="panel-title"><h2>Transaksi terbaru</h2>
            @if ($admin)<a href="{{ route('peminjaman.index') }}">Lihat semua</a>@endif</div>
        <div class="tabel-wrap">
            <table class="tabel">
                <thead><tr><th class="kiri">Peminjam</th><th class="kiri">Buku</th><th>Tanggal</th></tr></thead>
                <tbody>
                @forelse ($terbaru as $p)
                    <tr>
                        <td class="kiri strong">{{ $p->keanggotaan->anggota->nama }}</td>
                        <td class="kiri">{{ \Illuminate\Support\Str::limit($p->detail->first()?->eksemplar->buku->judul, 38) }}@if ($p->detail->count() > 1) <span class="badge info">+{{ $p->detail->count() - 1 }}</span>@endif</td>
                        <td>{{ tgl($p->tanggal_pinjam) }}</td>
                    </tr>
                @empty
                    <tr><td colspan="3" class="kosong"><strong>Belum ada transaksi</strong>Peminjaman pertama akan muncul di sini.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
    </section>
</div>
@endsection
