@extends('layouts.app')
@section('title', 'Peminjaman '.$peminjaman->kode_peminjaman)
@section('content')
<x-page-head :title="'Peminjaman '.$peminjaman->kode_peminjaman" :subtitle="'Dicatat oleh '.$peminjaman->petugas->name.' pada '.tgl($peminjaman->tanggal_pinjam)">
    <a class="btn btn-ghost" href="{{ route('peminjaman.index') }}">Kembali</a>
</x-page-head>
<section class="card card-pad">
    <dl class="meta" style="margin:0">
        <dt>Anggota</dt><dd><a href="{{ route('anggota.show', $peminjaman->keanggotaan->id_anggota) }}">{{ $peminjaman->keanggotaan->anggota->nama }}</a> ({{ $peminjaman->keanggotaan->anggota->nis }})</dd>
        <dt>Kelas</dt><dd>{{ $peminjaman->keanggotaan->kelas->nama_kelas }} · {{ $peminjaman->keanggotaan->tahunAjaran->kode_tahun_ajaran }}</dd>
        <dt>Catatan</dt><dd>{{ $peminjaman->catatan ?: '-' }}</dd>
    </dl>
</section>
<section class="card" style="margin-top:18px">
    <div class="panel-title"><h2>Buku dipinjam</h2></div>
    <div class="tabel-wrap"><table class="tabel">
        <thead><tr><th class="kiri">Buku</th><th>Barcode</th><th>Jatuh tempo</th><th>Aturan</th><th>Status</th><th>Denda</th></tr></thead>
        <tbody>
        @foreach ($peminjaman->detail as $d)
            @php $k = $d->pengembalian; @endphp
            <tr>
                <td class="kiri strong">{{ $d->eksemplar->buku->judul }}</td>
                <td>{{ $d->eksemplar->kode_barcode }}</td>
                <td>{{ tgl($d->tanggal_jatuh_tempo) }}</td>
                <td>{{ $d->aturan->masa_pinjam_hari }} hari · {{ rupiah($d->aturan->tarif_denda_per_hari) }}/hari</td>
                <td>@if ($k)<span class="badge ok">Kembali {{ tgl($k->tanggal_kembali) }}</span>@elseif ($d->tanggal_jatuh_tempo->lt(today()))<span class="badge danger">Terlambat</span>@else<span class="badge info">Dipinjam</span>@endif</td>
                <td>{{ $k ? rupiah($k->denda->sum('jumlah_denda')) : ($d->dendaSekarang() ? rupiah($d->dendaSekarang()).' (estimasi)' : '-') }}</td>
            </tr>
        @endforeach
        </tbody></table></div>
</section>
@endsection
