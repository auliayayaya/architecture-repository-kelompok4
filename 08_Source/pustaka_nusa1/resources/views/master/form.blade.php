@extends('layouts.app')
@section('title', ($row->exists ? 'Ubah ' : 'Tambah ').mb_strtolower($c['tunggal']))
@section('content')
<x-page-head :title="($row->exists ? 'Ubah ' : 'Tambah ').mb_strtolower($c['tunggal'])" :subtitle="$c['deskripsi'] ?? null" />
<form method="POST" class="card card-pad" action="{{ $row->exists ? route($c['route'].'.update', $row->getKey()) : route($c['route'].'.store') }}">
    @csrf @if ($row->exists) @method('PUT') @endif
    <div class="form-grid">
        @foreach ($c['fields'] as $f)
            @php $nilai = old($f['name'], $row->{$f['name']}); $wajib = str_contains($f['rules'] ?? '', 'required'); @endphp
            @if ($f['type'] === 'checkbox')
                <div class="field penuh"><label class="cek"><input type="checkbox" name="{{ $f['name'] }}" value="1" @checked(old($f['name'], (bool) $row->{$f['name']}))> {{ $f['label'] }}</label>@error($f['name'])<span class="galat">{{ $message }}</span>@enderror</div>
            @elseif ($f['type'] === 'select')
                <x-select-field :name="$f['name']" :label="$f['label']" :required="$wajib" kosong="Pilih…" :value="$nilai" :options="$f['options']()" />
            @elseif ($f['type'] === 'textarea')
                <x-field :name="$f['name']" :label="$f['label']" type="textarea" class="penuh" :value="$nilai" :hint="$f['hint'] ?? null" />
            @else
                <x-field :name="$f['name']" :label="$f['label']" :type="$f['type']" :value="$f['type'] === 'date' && $nilai ? \Illuminate\Support\Carbon::parse($nilai)->toDateString() : $nilai" :required="$wajib" :hint="$f['hint'] ?? null" />
            @endif
        @endforeach
    </div>
    <div class="form-aksi"><button class="btn btn-accent" type="submit">Simpan</button><a class="btn btn-ghost" href="{{ route($c['route'].'.index') }}">Batal</a></div>
</form>
@endsection
