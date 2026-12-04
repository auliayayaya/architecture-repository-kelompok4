@extends('layouts.app')
@section('title', $c['judul'])
@section('content')
<x-page-head :title="$c['judul']" :subtitle="$c['deskripsi'] ?? null">
    <a class="btn btn-accent" href="{{ route($c['route'].'.create') }}"><x-icon name="plus" :size="16" /> Tambah {{ mb_strtolower($c['tunggal']) }}</a>
</x-page-head>
<section class="card">
    <form class="filter" method="GET">
        <input class="input" type="search" name="q" value="{{ request('q') }}" placeholder="Cari…" aria-label="Cari">
        <button class="btn btn-ghost" type="submit">Cari</button>
    </form>
    <div class="tabel-wrap"><table class="tabel">
        <thead><tr>@foreach ($c['columns'] as $col)<th>{{ $col['label'] }}</th>@endforeach<th>Aksi</th></tr></thead>
        <tbody>
        @forelse ($rows as $row)
            <tr>
                @foreach ($c['columns'] as $col)
                    @if (isset($col['badge']))
                        @php [$warna, $teks] = $col['badge']($row); @endphp
                        <td><span class="badge {{ $warna }}">{{ $teks }}</span></td>
                    @else
                        <td @class(['strong' => $col['strong'] ?? false])>{{ $col['value']($row) }}</td>
                    @endif
                @endforeach
                <td><div class="aksi">
                    <a class="btn btn-ghost btn-sm" href="{{ route($c['route'].'.edit', $row->getKey()) }}"><x-icon name="edit" :size="14" /> Ubah</a>
                    <x-hapus :action="route($c['route'].'.destroy', $row->getKey())" />
                </div></td>
            </tr>
        @empty
            <tr><td colspan="{{ count($c['columns']) + 1 }}" class="kosong"><strong>Belum ada data</strong>Klik tombol Tambah untuk membuat data pertama.</td></tr>
        @endforelse
        </tbody></table></div>
    {{ $rows->links() }}
</section>
@endsection
