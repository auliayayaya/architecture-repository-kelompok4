@extends('layouts.app')
@section('title', 'Peminjaman baru')
@section('content')
<x-page-head title="Peminjaman baru" subtitle="Pilih anggota, lalu masukkan kode barcode setiap eksemplar yang dibawa." />
@unless ($aturan)
    <div class="flash galat">Belum ada aturan sirkulasi yang berlaku. <a href="{{ route('aturan-sirkulasi.create') }}">Buat aturan dulu</a>.</div>
@endunless
<form method="POST" action="{{ route('peminjaman.store') }}" class="card card-pad">
    @csrf
    <div class="form-grid">
        <div class="field penuh">
            <label for="f-id_keanggotaan">Anggota <span aria-hidden="true">*</span></label>
            <select id="f-id_keanggotaan" name="id_keanggotaan" class="input @error('id_keanggotaan') salah @enderror" required>
                <option value="">Pilih anggota (tahun ajaran aktif)</option>
                @foreach ($anggota as $k)
                    <option value="{{ $k->id_keanggotaan }}" @selected(old('id_keanggotaan') == $k->id_keanggotaan)>{{ $k->anggota->nama }} · {{ $k->anggota->nis }} · {{ $k->kelas->nama_kelas }}</option>
                @endforeach
            </select>
            @error('id_keanggotaan')<span class="galat">{{ $message }}</span>@enderror
        </div>

        <div class="field penuh" data-ulang data-ulang-maks="{{ $aturan->maks_buku_pinjam ?? 3 }}">
            <span class="label-teks">Kode eksemplar <span aria-hidden="true">*</span></span>
            <div data-ulang-daftar>
                @foreach (old('kode', ['']) as $kode)
                    <div class="baris-ulang">
                        <input class="input" type="text" name="kode[]" value="{{ $kode }}" list="daftar-eksemplar" placeholder="Ketik atau pindai barcode, mis. B000001-01" autocomplete="off" aria-label="Kode eksemplar">
                        <button type="button" class="btn btn-ghost btn-sm" data-ulang-hapus aria-label="Hapus baris"><x-icon name="trash" :size="14" /></button>
                    </div>
                @endforeach
            </div>
            <datalist id="daftar-eksemplar">@foreach ($eksemplar as $e)<option value="{{ $e->kode_barcode }}">{{ \Illuminate\Support\Str::limit($e->buku->judul, 60) }}</option>@endforeach</datalist>
            <div><button type="button" class="btn btn-ghost btn-sm" data-ulang-tambah><x-icon name="plus" :size="14" /> Tambah eksemplar</button></div>
            @error('kode')<span class="galat">{{ $message }}</span>@enderror
        </div>

        <x-field name="catatan" label="Catatan (opsional)" class="penuh" :value="old('catatan')" />
    </div>

    @if ($aturan)
        <p class="info-box" style="margin-top:18px">Aturan berlaku: masa pinjam <b>{{ $aturan->masa_pinjam_hari }} hari</b>, maksimal <b>{{ $aturan->maks_buku_pinjam }} buku</b>, denda <b>{{ rupiah($aturan->tarif_denda_per_hari) }}/hari</b> (maks. {{ rupiah($aturan->denda_maksimal) }}) setelah toleransi {{ $aturan->hari_toleransi }} hari. Tanggal pinjam: hari ini.</p>
    @endif
    <div class="form-aksi"><button class="btn btn-accent" type="submit">Simpan peminjaman</button><a class="btn btn-ghost" href="{{ route('peminjaman.index') }}">Batal</a></div>
</form>
@endsection
