@extends('layouts.app')
@section('title', 'Dashboard')
@section('content')
<section class="hero">
    <img class="logo" src="{{ asset('images/logo.svg') }}" alt="Logo SMA Negeri 9 Kota Jambi">
    <div>
        <h1>Halo, {{ auth()->user()->name }}</h1>
        <p>Selamat datang di perpustakaan SMA Negeri 9 Kota Jambi.</p>
        @if ($keanggotaan)<p>Kelas {{ $keanggotaan->kelas->nama_kelas }} · Tahun ajaran {{ $keanggotaan->tahunAjaran->kode_tahun_ajaran }} · Kartu {{ $keanggotaan->nomor_kartu }}</p>@endif
    </div>
</section>

@if (! $anggota)
    <div class="card card-pad" style="margin-top:18px"><div class="kosong"><strong>Akun Anda belum terhubung ke data anggota</strong>Hubungi petugas perpustakaan untuk menautkan NIS Anda.</div></div>
@else
    <div class="grid grid-stat">
        <div class="stat oranye"><div class="ikon"><x-icon name="swap" /></div><div class="angka">{{ $aktif->count() }}</div><div class="label">Buku sedang dipinjam</div></div>
        <div class="stat merah"><div class="ikon"><x-icon name="coin" /></div><div class="angka">{{ rupiah($dendaBelum) }}</div><div class="label">Denda belum dibayar</div></div>
        <a class="stat biru" href="{{ route('riwayat.index') }}"><div class="ikon"><x-icon name="clock" /></div><div class="angka">{{ $totalRiwayat }}</div><div class="label">Total buku pernah dipinjam</div></a>
    </div>

    <section class="card" style="margin-top:18px">
        <div class="panel-title"><h2>Pinjaman saya saat ini</h2><a href="{{ route('katalog.index') }}">Cari buku lain</a></div>
        <div class="tabel-wrap">
            <table class="tabel">
                <thead><tr><th class="kiri">Buku</th><th>Jatuh tempo</th><th>Status</th><th>Estimasi denda</th></tr></thead>
                <tbody>
                @forelse ($aktif as $d)
                    @php $telat = $d->hariTerlambatSekarang(); @endphp
                    <tr>
                        <td class="kiri strong">{{ $d->eksemplar->buku->judul }}<span class="kecil">{{ $d->eksemplar->buku->namaPengarang(' | ') }}</span></td>
                        <td>{{ tgl($d->tanggal_jatuh_tempo) }}</td>
                        <td>@if ($d->tanggal_jatuh_tempo->lt(today()))<span class="badge danger">Terlambat {{ $d->tanggal_jatuh_tempo->diffInDays(today()) }} hari</span>@else<span class="badge ok">Dipinjam</span>@endif</td>
                        <td>{{ $telat > 0 ? rupiah($d->dendaSekarang()) : '-' }}</td>
                    </tr>
                @empty
                    <tr><td colspan="4" class="kosong"><strong>Tidak ada pinjaman aktif</strong>Cari buku di menu Informasi Buku, lalu pinjam lewat petugas.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
    </section>
@endif
@endsection
