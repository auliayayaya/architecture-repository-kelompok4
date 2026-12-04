@if (session('sukses'))
    <div class="flash sukses" role="status"><x-icon name="check" :size="18" /> <span>{{ session('sukses') }}</span></div>
@endif
@if (session('galat'))
    <div class="flash galat" role="alert"><x-icon name="alert" :size="18" /> <span>{{ session('galat') }}</span></div>
@endif
@if ($errors->any() && ! $errors->has('email') && ! request()->routeIs('login', 'register'))
    <div class="flash galat" role="alert"><x-icon name="alert" :size="18" /> <span>Data belum bisa disimpan. Periksa kolom yang bertanda merah.</span></div>
@endif
