@props(['buku', 'besar' => false])
<div class="cover {{ $besar ? 'besar' : '' }}">
    <span>{{ mb_strtoupper(mb_substr($buku->judul, 0, 1)) }}</span>
    @if ($buku->coverUrl())
        <img src="{{ $buku->coverUrl() }}" alt="Sampul {{ $buku->judul }}" loading="lazy" referrerpolicy="no-referrer" onerror="this.remove()">
    @endif
</div>
