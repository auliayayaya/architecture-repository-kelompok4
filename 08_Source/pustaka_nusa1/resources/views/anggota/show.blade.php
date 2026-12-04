@extends('layouts.app')
@section('title', $anggota->nama)
@section('content')
<x-page-head :title="$anggota->nama" :subtitle="'NIS '.$anggota->nis.' · '.$anggota->kode_anggota">
    <a class="btn btn-ghost" href="{{ route('anggota.index') }}">Kembali</a>
    <button class="btn btn-ghost" type="button" onclick="window.print()"><x-icon name="printer" :size="16" /> Cetak kartu</button>
    <a class="btn" href="{{ route('anggota.edit', $anggota) }}"><x-icon name="edit" :size="16" /> Ubah</a>
</x-page-head>
<div class="grid grid-2" style="align-items:start">
    @include('anggota._kartu')
    <section class="card card-pad no-print">
        <dl class="meta" style="margin:0">
            <dt>Jenis kelamin</dt><dd>{{ $anggota->jenis_kelamin }}</dd>
            <dt>Alamat</dt><dd>{{ $anggota->alamat ?: '-' }}</dd>
            <dt>Akun login</dt><dd>{{ $anggota->user ? $anggota->user->email : 'Belum mendaftar' }}</dd>
            <dt>Status keanggotaan</dt><dd>{{ $keanggotaan?->status ?? '-' }}</dd>
            <dt>Denda belum dibayar</dt><dd>{{ rupiah($dendaBelum) }}</dd>
        </dl>
        <h3 style="margin:22px 0 8px">Riwayat keanggotaan</h3>
        <table class="tabel"><thead><tr><th>Tahun ajaran</th><th>Kelas</th><th>No. kartu</th><th>Status</th></tr></thead><tbody>
        @foreach ($anggota->keanggotaan->sortByDesc('id_keanggotaan') as $k)
            <tr><td>{{ $k->tahunAjaran->kode_tahun_ajaran }}</td><td>{{ $k->kelas->nama_kelas }}</td><td>{{ $k->nomor_kartu }}</td><td>{{ $k->status }}</td></tr>
        @endforeach
        </tbody></table>
    </section>
</div>
<section class="card no-print" style="margin-top:18px">
    <div class="panel-title"><h2>Sedang dipinjam</h2></div>
    <div class="tabel-wrap"><table class="tabel"><thead><tr><th class="kiri">Buku</th><th>Barcode</th><th>Jatuh tempo</th></tr></thead><tbody>
    @forelse ($aktif as $d)
        <tr><td class="kiri strong">{{ $d->eksemplar->buku->judul }}</td><td>{{ $d->eksemplar->kode_barcode }}</td><td>{{ tgl($d->tanggal_jatuh_tempo) }} @if ($d->tanggal_jatuh_tempo->lt(today()))<span class="badge danger">Terlambat</span>@endif</td></tr>
    @empty
        <tr><td colspan="3" class="kosong">Tidak ada pinjaman aktif.</td></tr>
    @endforelse
    </tbody></table></div>
</section>
@endsection
