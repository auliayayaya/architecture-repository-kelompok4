@extends('layouts.app')
@section('title', 'Denda')
@section('content')
<x-page-head title="Denda" subtitle="Denda dibuat otomatis saat pengembalian (terlambat, rusak berat, atau hilang). Di sini hanya mencatat pembayaran." />
<div class="grid grid-3">
    <div class="stat merah"><div class="ikon"><x-icon name="coin" /></div><div class="angka">{{ rupiah($total) }}</div><div class="label">Total denda</div></div>
    <div class="stat oranye"><div class="ikon"><x-icon name="alert" /></div><div class="angka">{{ rupiah($belum) }}</div><div class="label">Belum dibayar</div></div>
    <div class="stat hijau"><div class="ikon"><x-icon name="check" /></div><div class="angka">{{ rupiah($lunas) }}</div><div class="label">Sudah dibayar</div></div>
</div>
<section class="card" style="margin-top:18px">
    <form class="filter" method="GET">
        <input class="input" type="search" name="q" value="{{ request('q') }}" placeholder="Cari nama atau NIS siswa" aria-label="Cari">
        <select class="input" name="status" aria-label="Status"><option value="">Semua status</option><option @selected(request('status') === 'Belum Dibayar')>Belum Dibayar</option><option @selected(request('status') === 'Dibayar')>Dibayar</option></select>
        <button class="btn btn-ghost" type="submit">Terapkan</button>
    </form>
    <div class="tabel-wrap"><table class="tabel">
        <thead><tr><th class="kiri">Peminjam</th><th class="kiri">Buku</th><th>Jenis</th><th>Jumlah</th><th>Status</th><th>Aksi</th></tr></thead>
        <tbody>
        @forelse ($denda as $d)
            @php $det = $d->pengembalian->detail; @endphp
            <tr>
                <td class="kiri strong">{{ $det->peminjaman->keanggotaan->anggota->nama }}<span class="kecil">{{ tgl($d->pengembalian->tanggal_kembali) }}</span></td>
                <td class="kiri">{{ \Illuminate\Support\Str::limit($det->eksemplar->buku->judul, 44) }}</td>
                <td><span class="badge {{ $d->jenis_denda === 'Terlambat' ? 'warn' : 'danger' }}">{{ $d->jenis_denda }}</span><span class="kecil">{{ $d->keterangan }}</span></td>
                <td class="strong">{{ rupiah($d->jumlah_denda) }}</td>
                <td>@if ($d->sudahDibayar())<span class="badge ok">Dibayar</span><span class="kecil">{{ tgl($d->tanggal_bayar) }}</span>@else<span class="badge warn">Belum dibayar</span>@endif</td>
                <td><div class="aksi">
                    @unless ($d->sudahDibayar())
                        <form method="POST" action="{{ route('denda.update', $d) }}" data-konfirmasi="Tandai denda ini sudah dibayar?">@csrf @method('PUT')<input type="hidden" name="status_bayar" value="Dibayar"><button class="btn btn-ok btn-sm" type="submit"><x-icon name="check" :size="14" /> Tandai lunas</button></form>
                    @endunless
                    <a class="btn btn-ghost btn-sm" href="{{ route('denda.edit', $d) }}">Detail</a>
                </div></td>
            </tr>
        @empty
            <tr><td colspan="6" class="kosong"><strong>Belum ada denda</strong></td></tr>
        @endforelse
        </tbody></table></div>
    {{ $denda->links() }}
</section>
@endsection
