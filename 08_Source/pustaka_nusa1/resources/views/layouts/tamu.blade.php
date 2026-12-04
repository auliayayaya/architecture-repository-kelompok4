<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>@yield('title') · SIMPUS SMANES</title>
    <link rel="icon" type="image/svg+xml" href="{{ asset('images/favicon.svg') }}">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600&family=Raleway:wght@600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="{{ asset('css/app.css') }}">
</head>
<body>
<div class="tamu">
    <section class="tamu-sisi">
        <div class="merek">
            <img src="{{ asset('images/logo.svg') }}" alt="Logo SMA Negeri 9 Kota Jambi">
            <div><b>PUSTAKA NUSA</b><span>SMA Negeri 9 Kota Jambi</span></div>
        </div>
        <div>
            <h2>Semua kebutuhan perpustakaan ada dalam satu tempat.</h2>
            <p>Cari buku pelajaran, lihat pinjaman Anda, dan kelola sirkulasi perpustakaan disini.</p>
        </div>
        <small>Sistem Informasi Perpustakaan SMA Negeri 9 Kota Jambi</small>
    </section>
    <section class="tamu-form">
        <div class="kotak">
            @yield('content')
        </div>
    </section>
</div>
</body>
</html>
