<div>
    <div class="kartu-anggota">
        <div class="kepala"><img src="{{ asset('images/logo.svg') }}" alt=""><span>KARTU PERPUSTAKAAN<br><small>SMA Negeri 9 Kota Jambi</small></span></div>
        <div class="isi">
            <div class="foto">@if ($anggota->fotoUrl())<img src="{{ $anggota->fotoUrl() }}" alt="Foto {{ $anggota->nama }}">@else{{ $anggota->inisial() }}@endif</div>
            <div>
                <div class="nama">{{ $anggota->nama }}</div>
                <small>NIS {{ $anggota->nis }}</small>
                <small>{{ $keanggotaan?->kelas?->nama_kelas ?? 'Belum ada kelas' }}</small>
                <small>{{ $anggota->kode_anggota }}</small>
            </div>
        </div>
        <div class="nomor">{{ $keanggotaan?->nomor_kartu ?? '—' }}</div>
    </div>
</div>
