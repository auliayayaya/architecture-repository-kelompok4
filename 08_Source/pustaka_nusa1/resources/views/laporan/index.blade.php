@extends('layouts.app')
@section('title', 'Laporan')
@section('content')
<x-page-head title="Menu Laporan" subtitle="Pilih bulan dan tahun laporan yang ingin dibuka. Setiap bulan tetap tersedia meski datanya belum ada." />
<section class="card card-pad">
    <form method="GET" action="{{ route('laporan.index') }}" class="periode-form">
        <div class="field"><label for="bulan">Bulan</label>
            <select id="bulan" name="bulan" class="input">@foreach (range(1, 12) as $b)<option value="{{ $b }}" @selected($b == $bulan)>{{ nama_bulan($b) }}</option>@endforeach</select></div>
        <div class="field"><label for="tahun">Tahun</label>
            <select id="tahun" name="tahun" class="input">@foreach ($daftarTahun as $t)<option @selected($t == $tahun)>{{ $t }}</option>@endforeach</select></div>
        <button class="btn" type="submit">Tampilkan Periode</button>
    </form>
    <div class="periode-aktif">Periode aktif: <b>{{ nama_bulan($bulan) }} {{ $tahun }}</b></div>
</section>
<section class="card card-pad" style="margin-top:18px">
    <div class="laporan-menu">
        @foreach ($jenis as $kode => [$judul, $ikon])
            <a href="{{ route('laporan.show', ['jenis' => $kode, 'bulan' => $bulan, 'tahun' => $tahun]) }}"><x-icon class="ikon" :name="$ikon" :size="20" /> {{ $judul }}</a>
        @endforeach
    </div>
</section>
@endsection
