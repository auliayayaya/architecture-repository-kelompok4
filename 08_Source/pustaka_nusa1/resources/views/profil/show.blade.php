@extends('layouts.app')
@section('title', 'Profil Saya')
@section('content')
<x-page-head title="Profil Saya" subtitle="Perbarui data kontak dan kata sandi Anda." />
<div class="grid grid-2" style="align-items:start">
    <form method="POST" action="{{ route('profil.update') }}" class="card card-pad col-span-2">
        @csrf @method('PUT')
        <div class="form-grid">
            @if ($user->isSiswa())
                <div class="field"><span class="label-teks">Nama</span><div class="input" style="background:#f3f6fb">{{ $user->name }}</div><span class="hint">Nama siswa diatur oleh petugas.</span></div>
            @else
                <x-field name="name" label="Nama" :value="old('name', $user->name)" required />
            @endif
            <x-field name="email" label="Email" type="email" :value="old('email', $user->email)" required />
            <x-field name="no_hp" label="Nomor HP" :value="old('no_hp', $user->no_hp)" />
            <div class="field"><span class="label-teks">Peran</span><div class="input" style="background:#f3f6fb">{{ $user->peran->nama_peran }}</div></div>
            @if ($user->anggota)
                <x-field name="alamat" label="Alamat" type="textarea" class="penuh" :value="old('alamat', $user->anggota->alamat)" />
            @endif
        </div>
        <h2 style="margin:26px 0 14px;font-size:18px">Ganti kata sandi</h2>
        <div class="form-grid">
            <x-field name="password_lama" label="Kata sandi lama" type="password" autocomplete="current-password" class="penuh" />
            <x-field name="password" label="Kata sandi baru" type="password" hint="Kosongkan jika tidak ingin mengganti." autocomplete="new-password" />
            <x-field name="password_confirmation" label="Ulangi kata sandi baru" type="password" autocomplete="new-password" />
        </div>
        <div class="form-aksi"><button class="btn btn-accent" type="submit">Simpan perubahan</button></div>
    </form>

    @if ($user->anggota)
        @include('anggota._kartu', ['anggota' => $user->anggota, 'keanggotaan' => $keanggotaan])
    @endif
</div>
@endsection
