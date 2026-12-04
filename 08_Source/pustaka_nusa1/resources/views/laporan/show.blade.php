@extends('layouts.app')
@section('title', $judul)
@section('content')
<x-page-head :title="$judul" :subtitle="'Periode '.nama_bulan($bulan).' '.$tahun">
    <a class="btn btn-ghost" href="{{ route('laporan.index', ['bulan' => $bulan, 'tahun' => $tahun]) }}">Menu laporan</a>
    <a class="btn btn-ghost" href="{{ route('laporan.show', ['jenis' => $jenis, 'bulan' => $bulan, 'tahun' => $tahun, 'format' => 'csv']) }}"><x-icon name="download" :size="16" /> Unduh CSV</a>
    <button class="btn" type="button" onclick="window.print()"><x-icon name="printer" :size="16" /> Cetak</button>
</x-page-head>
<section class="card">
    <div class="kop-cetak"><h2>PERPUSTAKAAN SMA NEGERI 9 KOTA JAMBI</h2><p>{{ $judul }} · {{ nama_bulan($bulan) }} {{ $tahun }}</p></div>
    <div class="ringkasan">@foreach ($ringkasan as $label => $nilai)<div>{{ $label }}<b>{{ $nilai }}</b></div>@endforeach</div>
    <div class="tabel-wrap"><table class="tabel">
        <thead><tr>@foreach ($kolom as $k)<th>{{ $k }}</th>@endforeach</tr></thead>
        <tbody>
        @forelse ($baris as $b)
            <tr>@foreach ($b as $i => $sel)<td @class(['kiri' => in_array($kolom[$i], ['Judul', 'Judul buku', 'Nama', 'Anggota', 'Nama kategori'])])>{{ $sel }}</td>@endforeach</tr>
        @empty
            <tr><td colspan="{{ count($kolom) }}" class="kosong"><strong>Belum ada data pada periode ini</strong>Coba pilih bulan lain di Menu Laporan.</td></tr>
        @endforelse
        </tbody></table></div>
</section>
@endsection
