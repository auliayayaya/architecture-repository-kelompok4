@extends('layouts.app')
@section('title', 'Data Admin')
@section('content')
<x-page-head title="Data Admin" subtitle="Akun petugas: Admin Perpustakaan dan Kepala Perpustakaan. Akun siswa dibuat lewat pendaftaran NIS.">
    <a class="btn btn-accent" href="{{ route('users.create') }}"><x-icon name="plus" :size="16" /> Tambah akun</a>
</x-page-head>
<section class="card">
    <form class="filter" method="GET">
        <input class="input" type="search" name="q" value="{{ request('q') }}" placeholder="Cari nama atau email" aria-label="Cari">
        <select class="input" name="peran" aria-label="Peran"><option value="">Semua peran</option>@foreach ($peran as $p)<option value="{{ $p->id_peran }}" @selected(request('peran') == $p->id_peran)>{{ $p->nama_peran }}</option>@endforeach</select>
        <button class="btn btn-ghost" type="submit">Terapkan</button>
    </form>
    <div class="tabel-wrap"><table class="tabel">
        <thead><tr><th class="kiri">Nama</th><th>Email</th><th>No. HP</th><th>Peran</th><th>Status</th><th>Aksi</th></tr></thead>
        <tbody>
        @forelse ($users as $u)
            <tr>
                <td class="kiri strong">{{ $u->name }} @if ($u->id === auth()->id())<span class="badge info">Anda</span>@endif</td>
                <td>{{ $u->email }}</td><td>{{ $u->no_hp ?: '-' }}</td>
                <td><span class="badge {{ $u->isAdmin() ? 'info' : 'warn' }}">{{ $u->peran->nama_peran }}</span></td>
                <td><span class="badge {{ $u->aktif ? 'ok' : 'muted' }}">{{ $u->aktif ? 'Aktif' : 'Nonaktif' }}</span></td>
                <td><div class="aksi"><a class="btn btn-ghost btn-sm" href="{{ route('users.edit', $u->id) }}"><x-icon name="edit" :size="14" /> Ubah</a>
                    @if ($u->id !== auth()->id())<x-hapus :action="route('users.destroy', $u->id)" :pesan="'Hapus akun '.$u->name.'?'" />@endif</div></td>
            </tr>
        @empty
            <tr><td colspan="6" class="kosong"><strong>Akun tidak ditemukan</strong></td></tr>
        @endforelse
        </tbody></table></div>
    {{ $users->links() }}
</section>
@endsection
