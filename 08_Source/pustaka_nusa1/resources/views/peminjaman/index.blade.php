@extends('layouts.app')
@section('title', 'Peminjaman Buku')
@section('content')
<x-page-head title="Peminjaman Buku" subtitle="Satu transaksi bisa memuat beberapa eksemplar. Jatuh tempo dihitung dari aturan sirkulasi yang berlaku.">
    <a class="btn btn-accent" href="{{ route('peminjaman.create') }}"><x-icon name="plus" :size="16" /> Peminjaman baru</a>
</x-page-head>
<section class="card">
    <form class="filter" method="GET">
        <input class="input" type="search" name="q" value="{{ request('q') }}" placeholder="Cari kode, nama/NIS siswa, atau judul" aria-label="Cari">
        <button class="btn btn-ghost" type="submit">Cari</button>
    </form>
    <div class="tabel-wrap"><table class="tabel">
        <thead><tr><th>Kode</th><th class="kiri">Peminjam</th><th class="kiri">Buku</th><th>Tanggal pinjam</th><th>Status</th><th>Aksi</th></tr></thead>
        <tbody>
        @forelse ($peminjaman as $p)
            @php $sisa = $p->detail->filter(fn ($d) => ! $d->pengembalian)->count(); @endphp
            <tr>
                <td class="strong">{{ $p->kode_peminjaman }}</td>
                <td class="kiri strong">{{ $p->keanggotaan->anggota->nama }}<span class="kecil">{{ $p->keanggotaan->kelas->nama_kelas }}</span></td>
                <td class="kiri">@foreach ($p->detail as $d)<div>{{ \Illuminate\Support\Str::limit($d->eksemplar->buku->judul, 46) }}</div>@endforeach</td>
                <td>{{ tgl($p->tanggal_pinjam) }}</td>
                <td>@if ($sisa === 0)<span class="badge ok">Selesai</span>@else<span class="badge warn">{{ $sisa }} belum kembali</span>@endif</td>
                <td><a class="btn btn-ghost btn-sm" href="{{ route('peminjaman.show', $p) }}">Detail</a></td>
            </tr>
        @empty
            <tr><td colspan="6" class="kosong"><strong>Belum ada peminjaman</strong></td></tr>
        @endforelse
        </tbody></table></div>
    {{ $peminjaman->links() }}
</section>
@endsection
