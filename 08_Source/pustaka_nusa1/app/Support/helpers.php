<?php

if (! function_exists('rupiah')) {
    function rupiah($nilai): string
    {
        return 'Rp '.number_format((float) $nilai, 0, ',', '.');
    }
}

if (! function_exists('tgl')) {
    /** Format tanggal Indonesia, misal 25 Nov 2026. */
    function tgl($tanggal, string $format = 'd M Y'): string
    {
        if (! $tanggal) {
            return '-';
        }

        return \Illuminate\Support\Carbon::parse($tanggal)->translatedFormat($format);
    }
}

if (! function_exists('nama_bulan')) {
    function nama_bulan(int $bulan): string
    {
        return \Illuminate\Support\Carbon::create(2026, max(1, min(12, $bulan)), 1)->translatedFormat('F');
    }
}
