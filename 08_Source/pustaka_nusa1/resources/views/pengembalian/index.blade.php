@extends('layouts.app')
@section('title', 'Pengembalian Buku')
@section('content')
<x-page-head title="Pengembalian Buku" subtitle="Pilih kondisi buku lalu proses pengembalian. Keterlambatan dan denda dihitung otomatis." />
<section class="card">
    <div class="filter">
        <a class="btn {{ $tab === 'aktif' && ! request('terlambat') ? '' : 'btn-ghost' }}" href="{{ route('pengembalian.index') }}">Belum kembali ({{ $jumlahAktif }})</a>
        <a class="btn {{ request('terlambat') ? 'btn-danger' : 'btn-ghost' }}" href="{{ route('pengembalian.index', ['terlambat' => 1]) }}">Terlambat ({{ $jumlahTerlambat }})</a>
        <a class="btn {{ $tab === 'riwayat' ? '' : 'btn-ghost' }}" href="{{ route('pengembalian.index', ['tab' => 'riwayat']) }}">Riwayat ({{ $jumlahRiwayat }})</a>
    </div>
    <form class="filter" method="GET">
        <input type="hidden" name="tab" value="{{ $tab }}">@if (request('terlambat'))<input type="hidden" name="terlambat" value="1">@endif
        <input class="input" type="search" name="q" value="{{ request('q') }}" placeholder="Cari nama, NIS, barcode, atau judul" aria-label="Cari">
        <button class="btn btn-ghost" type="submit">Cari</button>
    </form>

    <div class="tabel-wrap"><table class="tabel">
    @if ($tab === 'aktif')
        <thead><tr><th class="kiri">Peminjam</th><th class="kiri">Buku</th><th>Jatuh tempo</th><th>Terlambat</th><th>Denda saat ini</th><th>Proses pengembalian</th></tr></thead>
        <tbody>
        @forelse ($baris as $d)
            @php $telat = $d->hariTerlambatSekarang(); @endphp
            <tr>
                <td class="kiri strong">{{ $d->peminjaman->keanggotaan->anggota->nama }}<span class="kecil">{{ $d->peminjaman->keanggotaan->kelas->nama_kelas }}</span></td>
                <td class="kiri">{{ \Illuminate\Support\Str::limit($d->eksemplar->buku->judul, 48) }}<span class="kecil">{{ $d->eksemplar->kode_barcode }}</span></td>
                <td>{{ tgl($d->tanggal_jatuh_tempo) }}</td>
                <td>@if ($d->tanggal_jatuh_tempo->lt(today()))<span class="badge danger">{{ $telat }} hari</span>@else<span class="badge ok">Tepat waktu</span>@endif</td>
                <td>{{ $telat > 0 ? rupiah($d->dendaSekarang()) : '-' }}</td>
                <td>
                    <form method="POST" action="{{ route('pengembalian.store') }}" class="aksi" data-konfirmasi="Proses pengembalian buku ini?">
                        @csrf
                        <input type="hidden" name="id_detail_peminjaman" value="{{ $d->id_detail_peminjaman }}">
                        <select class="input" name="kondisi_kembali" style="min-height:34px;padding:4px 8px;width:auto" aria-label="Kondisi buku">
                            @foreach (\App\Models\Eksemplar::KONDISI as $kond)<option>{{ $kond }}</option>@endforeach
                        </select>
                        <button class="btn btn-ok btn-sm" type="submit"><x-icon name="check" :size="14" /> Kembalikan</button>
                    </form>
                </td>
            </tr>
        @empty
            <tr><td colspan="6" class="kosong"><strong>Tidak ada buku yang perlu dikembalikan</strong></td></tr>
        @endforelse
        </tbody>
    @else
        <thead><tr><th class="kiri">Peminjam</th><th class="kiri">Buku</th><th>Jatuh tempo</th><th>Tanggal kembali</th><th>Terlambat</th><th>Kondisi</th><th>Denda</th></tr></thead>
        <tbody>
        @forelse ($baris as $p)
            @php $jumlah = $p->denda->sum('jumlah_denda'); @endphp
            <tr>
                <td class="kiri strong">{{ $p->detail->peminjaman->keanggotaan->anggota->nama }}</td>
                <td class="kiri">{{ \Illuminate\Support\Str::limit($p->detail->eksemplar->buku->judul, 48) }}</td>
                <td>{{ tgl($p->detail->tanggal_jatuh_tempo) }}</td>
                <td>{{ tgl($p->tanggal_kembali) }}</td>
                <td>{{ $p->hari_terlambat > 0 ? $p->hari_terlambat.' hari' : '-' }}</td>
                <td><span class="badge {{ $p->kondisi_kembali === 'Baik' ? 'ok' : 'warn' }}">{{ $p->kondisi_kembali }}</span></td>
                <td>{{ $jumlah > 0 ? rupiah($jumlah) : '-' }}</td>
            </tr>
        @empty
            <tr><td colspan="7" class="kosong"><strong>Belum ada riwayat pengembalian</strong></td></tr>
        @endforelse
        </tbody>
    @endif
    </table></div>
    {{ $baris->links() }}
</section>
@endsection
