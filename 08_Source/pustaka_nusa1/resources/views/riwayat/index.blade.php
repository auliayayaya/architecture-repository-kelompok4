@extends('layouts.app')
@section('title', 'Riwayat Saya')
@section('content')
<x-page-head title="Riwayat peminjaman saya" subtitle="Semua buku yang pernah Anda pinjam, termasuk denda jika ada." />
<section class="card">
    @if (! $riwayat)
        <div class="kosong"><strong>Akun belum terhubung ke data anggota</strong>Hubungi petugas perpustakaan.</div>
    @else
    <div class="tabel-wrap">
        <table class="tabel">
            <thead><tr><th class="kiri">Buku</th><th>Tanggal pinjam</th><th>Jatuh tempo</th><th>Tanggal kembali</th><th>Status</th><th>Denda</th></tr></thead>
            <tbody>
            @forelse ($riwayat as $d)
                @php $kembali = $d->pengembalian; $denda = $kembali?->denda->sum('jumlah_denda') ?? 0; @endphp
                <tr>
                    <td class="kiri strong">{{ $d->eksemplar->buku->judul }}</td>
                    <td>{{ tgl($d->peminjaman->tanggal_pinjam) }}</td>
                    <td>{{ tgl($d->tanggal_jatuh_tempo) }}</td>
                    <td>{{ tgl($kembali?->tanggal_kembali) }}</td>
                    <td>@if ($kembali)<span class="badge ok">Dikembalikan</span>@elseif ($d->tanggal_jatuh_tempo->lt(today()))<span class="badge danger">Terlambat</span>@else<span class="badge info">Dipinjam</span>@endif</td>
                    <td>@if ($denda > 0){{ rupiah($denda) }} <span class="badge {{ $kembali->denda->every(fn ($x) => $x->sudahDibayar()) ? 'ok' : 'warn' }}">{{ $kembali->denda->every(fn ($x) => $x->sudahDibayar()) ? 'Lunas' : 'Belum bayar' }}</span>@else - @endif</td>
                </tr>
            @empty
                <tr><td colspan="6" class="kosong"><strong>Belum ada riwayat</strong>Pinjaman pertama Anda akan tercatat di sini.</td></tr>
            @endforelse
            </tbody>
        </table>
    </div>
    {{ $riwayat->links() }}
    @endif
</section>
@endsection
