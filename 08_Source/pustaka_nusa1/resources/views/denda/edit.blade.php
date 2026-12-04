@extends('layouts.app')
@section('title', 'Pembayaran denda')
@section('content')
@php $det = $denda->pengembalian->detail; @endphp
<x-page-head title="Pembayaran denda" subtitle="Nominal tidak bisa diubah manual; dihitung dari aturan sirkulasi saat pengembalian." />
<form method="POST" action="{{ route('denda.update', $denda) }}" class="card card-pad">
    @csrf @method('PUT')
    <dl class="meta" style="margin:0 0 22px">
        <dt>Peminjam</dt><dd>{{ $det->peminjaman->keanggotaan->anggota->nama }}</dd>
        <dt>Buku</dt><dd>{{ $det->eksemplar->buku->judul }}</dd>
        <dt>Jenis denda</dt><dd>{{ $denda->jenis_denda }} · {{ $denda->keterangan }}</dd>
        <dt>Jumlah</dt><dd><b>{{ rupiah($denda->jumlah_denda) }}</b></dd>
        <dt>Penerima pembayaran</dt><dd>{{ $denda->penerima?->name ?? '-' }}</dd>
    </dl>
    <div class="form-grid">
        <x-select-field name="status_bayar" label="Status pembayaran" required :value="old('status_bayar', $denda->status_bayar)" :options="['Belum Dibayar' => 'Belum Dibayar', 'Dibayar' => 'Dibayar']" />
        <x-field name="tanggal_bayar" label="Tanggal bayar" type="date" :value="old('tanggal_bayar', $denda->tanggal_bayar?->toDateString())" hint="Kosongkan untuk memakai hari ini." />
        <x-field name="keterangan" label="Keterangan" class="penuh" :value="old('keterangan', $denda->keterangan)" />
    </div>
    <div class="form-aksi"><button class="btn btn-accent" type="submit">Simpan</button><a class="btn btn-ghost" href="{{ route('denda.index') }}">Kembali</a></div>
</form>
@endsection
