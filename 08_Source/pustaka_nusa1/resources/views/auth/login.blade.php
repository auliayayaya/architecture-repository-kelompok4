@extends('layouts.tamu')
@section('title', 'Masuk')
@section('content')
    <h1>Masuk</h1>
    <p class="sub">Gunakan akun yang diberikan perpustakaan.</p>

    <form method="POST" action="{{ route('login.store') }}" novalidate>
        @csrf
        <div class="field">
            <label for="email">Email</label>
            <input id="email" class="input @error('email') salah @enderror" type="email" name="email" value="{{ old('email') }}" autocomplete="username" required autofocus>
            @error('email')<span class="galat">{{ $message }}</span>@enderror
        </div>
        <div class="field">
            <label for="password">Kata sandi</label>
            <input id="password" class="input" type="password" name="password" autocomplete="current-password" required>
            @error('password')<span class="galat">{{ $message }}</span>@enderror
        </div>
        <label class="cek"><input type="checkbox" name="ingat" value="1"> Ingat saya di perangkat ini</label>
        <button type="submit" class="btn btn-accent btn-blok" style="margin-top:14px">Masuk</button>
    </form>

    <p class="alt">Siswa belum punya akun? <a href="{{ route('register') }}">Daftar dengan NIS</a></p>

@endsection
