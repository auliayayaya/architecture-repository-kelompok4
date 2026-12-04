<?php

namespace App\Services;

use DateTimeImmutable;
use DateTimeInterface;
use DateTimeZone;

/**
 * Rumus denda keterlambatan (murni PHP, tanpa database agar mudah diuji):
 *
 *   hari_terlambat = max(0, tgl_kembali - jatuh_tempo - hari_toleransi)
 *   denda          = min(hari_terlambat x tarif_per_hari, denda_maksimal)
 */
class DendaCalculator
{
    public static function hariTerlambat(DateTimeInterface $jatuhTempo, DateTimeInterface $tanggalKembali, int $hariToleransi = 0): int
    {
        $utc = new DateTimeZone('UTC');
        $a = new DateTimeImmutable($jatuhTempo->format('Y-m-d'), $utc);
        $b = new DateTimeImmutable($tanggalKembali->format('Y-m-d'), $utc);

        $selisih = intdiv($b->getTimestamp() - $a->getTimestamp(), 86400);

        return max(0, $selisih - max(0, $hariToleransi));
    }

    public static function denda(int $hariTerlambat, int $tarifPerHari, int $dendaMaksimal): int
    {
        return (int) min(max(0, $hariTerlambat) * max(0, $tarifPerHari), max(0, $dendaMaksimal));
    }
}
