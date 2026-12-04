@extends('layouts.tamu')
@section('title', 'Akses ditolak')
@section('content')
    <div class="galat-halaman" style="min-height:auto">
        <div>
            <div class="kode">403</div>
            <h1>Akses ditolak</h1>
            <p class="sub">{{ $exception->getMessage() ?: 'Anda tidak memiliki akses ke halaman ini.' }}</p>
            <a class="btn" href="{{ url('/') }}">Kembali ke beranda</a>
        </div>
    </div>
@endsection
