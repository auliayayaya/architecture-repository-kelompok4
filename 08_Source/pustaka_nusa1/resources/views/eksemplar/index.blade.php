@extends('layouts.app')
@section('title', 'Data Eksemplar')
@section('content')
<x-page-head title="Data Eksemplar" subtitle="Setiap salinan fisik punya kode barcode sendiri.">
    <a class="btn btn-accent" href="{{ route('eksemplar.create') }}"><x-icon name="plus" :size="16" /> Tambah eksemplar</a>
</x-page-head>
<section class="card">
    <form class="filter" method="GET">
        <input class="input" type="search" name="q" value="{{ request('q') }}" placeholder="Cari barcode atau judul" aria-label="Cari">
        <select class="input" name="status" aria-label="Status"><option value="">Semua status</option>@foreach (\App\Models\Eksemplar::STATUS as $s)<option @selected(request('status') === $s)>{{ $s }}</option>@endforeach</select>
        <button class="btn btn-ghost" type="submit">Terapkan</button>
    </form>
    <div class="tabel-wrap"><table class="tabel">
        <thead><tr><th>Barcode</th><th class="kiri">Judul</th><th>Kondisi</th><th>Status</th><th>Rak</th><th>Aksi</th></tr></thead>
        <tbody>
        @forelse ($eksemplar as $e)
            <tr>
                <td class="strong">{{ $e->kode_barcode }}</td>
                <td class="kiri"><a href="{{ route('buku.show', $e->id_buku) }}">{{ \Illuminate\Support\Str::limit($e->buku->judul, 60) }}</a></td>
                <td>{{ $e->kondisi }}</td>
                <td><span class="badge {{ ['Tersedia' => 'ok', 'Dipinjam' => 'info', 'Dalam Perbaikan' => 'warn', 'Hilang' => 'danger'][$e->status] }}">{{ $e->status }}</span></td>
                <td>{{ $e->rak ?: '-' }}</td>
                <td><div class="aksi"><a class="btn btn-ghost btn-sm" href="{{ route('eksemplar.edit', $e) }}"><x-icon name="edit" :size="14" /> Ubah</a><x-hapus :action="route('eksemplar.destroy', $e)" :pesan="'Hapus eksemplar '.$e->kode_barcode.'?'" /></div></td>
            </tr>
        @empty
            <tr><td colspan="6" class="kosong"><strong>Eksemplar tidak ditemukan</strong></td></tr>
        @endforelse
        </tbody></table></div>
    {{ $eksemplar->links() }}
</section>
@endsection
