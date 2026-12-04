@extends('layouts.app')
@section('title', 'Audit Log')
@section('content')
<x-page-head title="Audit Log" subtitle="Catatan login, logout, serta tambah, ubah, dan hapus data." />
<section class="card">
    <form class="filter" method="GET">
        <input class="input" type="search" name="q" value="{{ request('q') }}" placeholder="Cari pengguna, tabel, atau keterangan" aria-label="Cari">
        <select class="input" name="aksi" aria-label="Aksi"><option value="">Semua aksi</option>@foreach ($aksi as $a)<option @selected(request('aksi') === $a)>{{ $a }}</option>@endforeach</select>
        <button class="btn btn-ghost" type="submit">Terapkan</button>
    </form>
    <div class="tabel-wrap"><table class="tabel">
        <thead><tr><th>Waktu</th><th class="kiri">Pengguna</th><th>Aksi</th><th>Tabel</th><th class="kiri">Keterangan</th><th>IP</th></tr></thead>
        <tbody>
        @forelse ($log as $l)
            <tr>
                <td>{{ tgl($l->dibuat_pada, 'd M Y H:i') }}</td>
                <td class="kiri">{{ $l->user?->name ?? '-' }}</td>
                <td><span class="badge {{ ['tambah' => 'ok', 'ubah' => 'info', 'hapus' => 'danger'][$l->aksi] ?? 'muted' }}">{{ $l->aksi }}</span></td>
                <td>{{ $l->nama_tabel ?: '-' }}</td>
                <td class="kiri">{{ $l->keterangan }}</td>
                <td>{{ $l->ip_address }}</td>
            </tr>
        @empty
            <tr><td colspan="6" class="kosong"><strong>Belum ada catatan</strong></td></tr>
        @endforelse
        </tbody></table></div>
    {{ $log->links() }}
</section>
@endsection
