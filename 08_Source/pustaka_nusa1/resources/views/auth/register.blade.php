@extends('layouts.tamu')
@section('title', 'Daftar akun siswa')
@section('content')
    <h1>Daftar akun siswa</h1>
    <p class="sub">NIS Anda harus sudah didata sebagai anggota perpustakaan. Jika belum, minta petugas mendaftarkannya.</p>

    <form method="POST" action="{{ route('register.store') }}" novalidate>
        @csrf
        <x-field name="nis" label="NIS" :value="old('nis')" required autofocus inputmode="numeric" />
        <x-field name="email" label="Email" type="email" :value="old('email')" required autocomplete="email" />
        <x-field name="no_hp" label="Nomor HP (opsional)" :value="old('no_hp')" autocomplete="tel" />
        <x-field name="password" label="Kata sandi" type="password" hint="Minimal 8 karakter." required autocomplete="new-password" />
        <x-field name="password_confirmation" label="Ulangi kata sandi" type="password" required autocomplete="new-password" />
        <button type="submit" class="btn btn-accent btn-blok">Buat akun</button>
    </form>

    <p class="alt">Sudah punya akun? <a href="{{ route('login') }}">Masuk</a></p>
@endsection
