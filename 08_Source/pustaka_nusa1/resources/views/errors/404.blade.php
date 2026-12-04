@extends('layouts.tamu')
@section('title', 'Halaman tidak ditemukan')
@section('content')
    <div class="galat-halaman" style="min-height:auto">
        <div>
            <div class="kode">404</div>
            <h1>Halaman tidak ditemukan</h1>
            <p class="sub">Alamat yang Anda buka tidak ada atau datanya sudah dihapus.</p>
            <a class="btn" href="{{ url('/') }}">Kembali ke beranda</a>
        </div>
    </div>
@endsection
