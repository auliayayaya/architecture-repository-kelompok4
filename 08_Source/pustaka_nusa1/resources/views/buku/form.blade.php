@extends('layouts.app')
@section('title', $buku->exists ? 'Ubah buku' : 'Tambah buku')
@section('content')
<x-page-head :title="$buku->exists ? 'Ubah buku' : 'Tambah buku'" subtitle="Jumlah stok tidak diisi di sini; tambahkan eksemplar setelah buku tersimpan." />
<form method="POST" enctype="multipart/form-data" class="card card-pad" action="{{ $buku->exists ? route('buku.update', $buku) : route('buku.store') }}">
    @csrf @if ($buku->exists) @method('PUT') @endif
    <div class="form-grid">
        <x-field name="judul" label="Judul buku" class="penuh" :value="old('judul', $buku->judul)" required />

        <div class="field penuh" data-ulang data-ulang-maks="8">
            <span class="label-teks">Pengarang <span aria-hidden="true">*</span></span>
            <div data-ulang-daftar>
                @foreach ($penulisTerisi as $nama)
                    <div class="baris-ulang">
                        <input class="input" type="text" name="pengarang[]" value="{{ $nama }}" list="daftar-pengarang" placeholder="Nama pengarang" aria-label="Nama pengarang">
                        <button type="button" class="btn btn-ghost btn-sm" data-ulang-hapus aria-label="Hapus pengarang"><x-icon name="trash" :size="14" /></button>
                    </div>
                @endforeach
            </div>
            <datalist id="daftar-pengarang">@foreach ($daftarPengarang as $n)<option value="{{ $n }}">@endforeach</datalist>
            <div><button type="button" class="btn btn-ghost btn-sm" data-ulang-tambah><x-icon name="plus" :size="14" /> Tambah pengarang</button></div>
            <span class="hint">Urutan baris menentukan urutan pengarang. Nama yang belum ada otomatis ditambahkan ke Data Pengarang.</span>
            @error('pengarang')<span class="galat">{{ $message }}</span>@enderror
        </div>

        <x-select-field name="id_kategori" label="Kategori" required kosong="Pilih kategori" :value="old('id_kategori', $buku->id_kategori)" :options="$kategori->pluck('nama_kategori', 'id_kategori')->all()" />
        <x-select-field name="id_penerbit" label="Penerbit" required kosong="Pilih penerbit" :value="old('id_penerbit', $buku->id_penerbit)" :options="$penerbit->pluck('nama_penerbit', 'id_penerbit')->all()" />
        <x-select-field name="id_jenis_koleksi" label="Jenis koleksi" required kosong="Pilih jenis koleksi" :value="old('id_jenis_koleksi', $buku->id_jenis_koleksi)" :options="$jenis->pluck('nama_jenis', 'id_jenis_koleksi')->all()" />
        <x-field name="isbn" label="ISBN" :value="old('isbn', $buku->isbn)" />
        <x-field name="tahun_terbit" label="Tahun terbit" type="number" :value="old('tahun_terbit', $buku->tahun_terbit)" min="1900" />
        <x-field name="jumlah_halaman" label="Jumlah halaman" type="number" :value="old('jumlah_halaman', $buku->jumlah_halaman)" min="1" />
        <x-field name="bahasa" label="Bahasa" :value="old('bahasa', $buku->bahasa)" required />
        <x-field name="nomor_panggil" label="Nomor panggil" :value="old('nomor_panggil', $buku->nomor_panggil)" hint="Kosongkan untuk dibuat otomatis dari kode DDC dan pengarang." />

        <div class="field">
            <label for="f-cover">Sampul (unggah berkas)</label>
            <input id="f-cover" class="input" type="file" name="cover" accept="image/*">
            @error('cover')<span class="galat">{{ $message }}</span>@enderror
        </div>
        <x-field name="cover_url" label="atau alamat gambar sampul" type="url" :value="old('cover_url', str_starts_with((string) $buku->cover, 'http') ? $buku->cover : '')" hint="Dipakai jika tidak ada berkas yang diunggah." />
        <x-field name="sinopsis" label="Sinopsis" type="textarea" class="penuh" :value="old('sinopsis', $buku->sinopsis)" rows="5" />
    </div>
    <div class="form-aksi"><button class="btn btn-accent" type="submit">Simpan</button><a class="btn btn-ghost" href="{{ $buku->exists ? route('buku.show', $buku) : route('buku.index') }}">Batal</a></div>
</form>
@endsection
