@if ($paginator->hasPages())
    <div class="paging">
        <div>Menampilkan {{ $paginator->firstItem() }}–{{ $paginator->lastItem() }} dari {{ $paginator->total() }} data</div>
        <nav aria-label="Halaman">
            <ul>
                @if ($paginator->onFirstPage())
                    <li class="mati"><span class="hal">‹</span></li>
                @else
                    <li><a href="{{ $paginator->previousPageUrl() }}" rel="prev" aria-label="Sebelumnya">‹</a></li>
                @endif

                @foreach ($elements as $element)
                    @if (is_string($element))
                        <li class="mati"><span class="hal">{{ $element }}</span></li>
                    @endif
                    @if (is_array($element))
                        @foreach ($element as $page => $url)
                            @if ($page == $paginator->currentPage())
                                <li class="aktif"><span class="hal" aria-current="page">{{ $page }}</span></li>
                            @else
                                <li><a href="{{ $url }}">{{ $page }}</a></li>
                            @endif
                        @endforeach
                    @endif
                @endforeach

                @if ($paginator->hasMorePages())
                    <li><a href="{{ $paginator->nextPageUrl() }}" rel="next" aria-label="Berikutnya">›</a></li>
                @else
                    <li class="mati"><span class="hal">›</span></li>
                @endif
            </ul>
        </nav>
    </div>
@endif
