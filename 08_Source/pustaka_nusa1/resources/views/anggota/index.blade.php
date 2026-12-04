@extends('layouts.app')
@section('title', 'Data Anggota')
@section('content')
<x-page-head title="Data Anggota" subtitle="Siswa yang terdaftar sebagai anggota perpustakaan. Kelas dan nomor kartu dicatat per tahun ajaran.">
    <a class="btn btn-accent" href="{{ route('anggota.create') }}"><x-icon name="plus" :size="16" /> Tambah anggota</a>
</x-page-head>
<section class="card">
    <form class="filter" method="GET">
        <input class="input" type="search" name="q" value="{{ request('q') }}" placeholder="Cari nama, NIS, atau kode" aria-label="Cari">
        <select class="input" name="kelas" aria-label="Kelas"><option value="">Semua kelas (tahun aktif)</option>@foreach ($kelas as $k)<option value="{{ $k->id_kelas }}" @selected(request('kelas') == $k->id_kelas)>{{ $k->nama_kelas }}</option>@endforeach</select>
        <button class="btn btn-ghost" type="submit">Terapkan</button>
    </form>
    <div class="tabel-wrap"><table class="tabel">
        <thead><tr><th>Kode</th><th class="kiri">Nama</th><th>NIS</th><th>Kelas</th><th>Tahun ajaran</th><th>No. kartu</th><th>Akun</th><th>Aksi</th></tr></thead>
        <tbody>
        @forelse ($anggota as $a)
            @php $k = $a->keanggotaanAktif; @endphp
            <tr>
                <td>{{ $a->kode_anggota }}</td>
                <td class="kiri strong"><a href="{{ route('anggota.show', $a) }}">{{ $a->nama }}</a><span class="kecil">{{ $a->jenis_kelamin }}</span></td>
                <td>{{ $a->nis }}</td>
                <td>{{ $k?->kelas->nama_kelas ?? '-' }}</td>
                <td>{{ $k?->tahunAjaran->kode_tahun_ajaran ?? '-' }}</td>
                <td>{{ $k?->nomor_kartu ?? '-' }}@if ($k && $k->status !== 'Aktif')<span class="kecil">{{ $k->status }}</span>@endif</td>
                <td><span class="badge {{ $a->user ? 'ok' : 'muted' }}">{{ $a->user ? 'Terhubung' : 'Belum' }}</span></td>
                <td><div class="aksi"><a class="btn btn-ghost btn-sm" href="{{ route('anggota.edit', $a) }}"><x-icon name="edit" :size="14" /> Ubah</a><x-hapus :action="route('anggota.destroy', $a)" :pesan="'Hapus anggota '.$a->nama.'?'" /></div></td>
            </tr>
        @empty
            <tr><td colspan="8" class="kosong"><strong>Anggota tidak ditemukan</strong></td></tr>
        @endforelse
        </tbody></table></div>
    {{ $anggota->links() }}
</section>
@endsection
