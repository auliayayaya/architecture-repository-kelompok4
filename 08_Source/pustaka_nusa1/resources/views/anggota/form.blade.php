@extends('layouts.app')
@section('title', $anggota->exists ? 'Ubah anggota' : 'Tambah anggota')
@section('content')
<x-page-head :title="$anggota->exists ? 'Ubah anggota' : 'Tambah anggota'" subtitle="Tahun ajaran mengikuti kelas yang dipilih. Kode anggota dan nomor kartu dibuat otomatis jika dikosongkan." />
<form method="POST" enctype="multipart/form-data" class="card card-pad" action="{{ $anggota->exists ? route('anggota.update', $anggota) : route('anggota.store') }}">
    @csrf @if ($anggota->exists) @method('PUT') @endif
    <h2 style="font-size:17px;margin-bottom:14px">Identitas</h2>
    <div class="form-grid">
        <x-field name="nis" label="NIS" :value="old('nis', $anggota->nis)" required inputmode="numeric" />
        <x-field name="nama" label="Nama lengkap" :value="old('nama', $anggota->nama)" required />
        <x-select-field name="jenis_kelamin" label="Jenis kelamin" required :value="old('jenis_kelamin', $anggota->jenis_kelamin)" :options="['Laki-laki' => 'Laki-laki', 'Perempuan' => 'Perempuan']" />
        <x-field name="kode_anggota" label="Kode anggota" :value="old('kode_anggota', $anggota->kode_anggota)" hint="Kosongkan untuk dibuat otomatis (AGT-0001, …)." />
        <x-field name="alamat" label="Alamat" type="textarea" class="penuh" :value="old('alamat', $anggota->alamat)" />
        <div class="field penuh">
            <label for="f-foto_kartu">Foto kartu</label>
            <input id="f-foto_kartu" class="input" type="file" name="foto_kartu" accept="image/*">
            <span class="hint">JPG/PNG, maksimal 2 MB.@if ($anggota->foto_kartu) Foto saat ini akan diganti jika Anda memilih berkas baru.@endif</span>
            @error('foto_kartu')<span class="galat">{{ $message }}</span>@enderror
        </div>
    </div>
    <h2 style="font-size:17px;margin:26px 0 14px">Keanggotaan</h2>
    <div class="form-grid">
        <x-select-field name="id_kelas" label="Kelas" required kosong="Pilih kelas" :value="old('id_kelas', $keanggotaan->id_kelas)">
            @foreach ($kelasGrup as $tahun => $daftar)
                <optgroup label="Tahun ajaran {{ $tahun }}">
                    @foreach ($daftar as $k)<option value="{{ $k->id_kelas }}" @selected((string) old('id_kelas', $keanggotaan->id_kelas) === (string) $k->id_kelas)>{{ $k->nama_kelas }}</option>@endforeach
                </optgroup>
            @endforeach
        </x-select-field>
        <x-select-field name="status" label="Status" required :value="old('status', $keanggotaan->status ?? 'Aktif')" :options="['Aktif' => 'Aktif', 'Nonaktif' => 'Nonaktif', 'Lulus' => 'Lulus']" />
        <x-field name="nomor_kartu" label="Nomor kartu" :value="old('nomor_kartu', $keanggotaan->nomor_kartu)" hint="Kosongkan untuk dibuat otomatis." />
    </div>
    <div class="form-aksi"><button class="btn btn-accent" type="submit">Simpan</button><a class="btn btn-ghost" href="{{ route('anggota.index') }}">Batal</a></div>
</form>
@endsection
