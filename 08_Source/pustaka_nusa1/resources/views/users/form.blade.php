@extends('layouts.app')
@section('title', $user->exists ? 'Ubah akun' : 'Tambah akun')
@section('content')
@php $diriSendiri = $user->exists && $user->id === auth()->id(); @endphp
<x-page-head :title="$user->exists ? 'Ubah akun' : 'Tambah akun'" subtitle="Admin tidak bisa menonaktifkan atau menurunkan peran akunnya sendiri." />
<form method="POST" class="card card-pad" action="{{ $user->exists ? route('users.update', $user->id) : route('users.store') }}">
    @csrf @if ($user->exists) @method('PUT') @endif
    <div class="form-grid">
        <x-field name="name" label="Nama lengkap" :value="old('name', $user->name)" required />
        <x-field name="email" label="Email" type="email" :value="old('email', $user->email)" required />
        <x-field name="no_hp" label="Nomor HP" :value="old('no_hp', $user->no_hp)" />
        <x-select-field name="id_peran" label="Peran" required :disabled="$diriSendiri" :value="old('id_peran', $user->id_peran)" :options="$peran->pluck('nama_peran', 'id_peran')->all()" kosong="Pilih peran" />
        <x-field name="password" :label="$user->exists ? 'Kata sandi baru' : 'Kata sandi'" type="password" :required="! $user->exists" :hint="($user->exists ? 'Kosongkan jika tidak diganti. ' : '').'Minimal 8 karakter.'" autocomplete="new-password" />
        <x-field name="password_confirmation" label="Ulangi kata sandi" type="password" autocomplete="new-password" />
        <div class="field penuh"><label class="cek"><input type="checkbox" name="aktif" value="1" @checked(old('aktif', $user->aktif ?? true)) @disabled($diriSendiri)> Akun aktif (bisa masuk ke sistem)</label></div>
    </div>
    <div class="form-aksi"><button class="btn btn-accent" type="submit">Simpan</button><a class="btn btn-ghost" href="{{ route('users.index') }}">Batal</a></div>
</form>
@endsection
