<?php

namespace Tests\Unit;

use App\Services\DendaCalculator;
use DateTimeImmutable;
use PHPUnit\Framework\TestCase;

class DendaCalculatorTest extends TestCase
{
    private function hari(string $jatuhTempo, string $kembali, int $toleransi = 0): int
    {
        return DendaCalculator::hariTerlambat(new DateTimeImmutable($jatuhTempo), new DateTimeImmutable($kembali), $toleransi);
    }

    public function test_tepat_waktu_tidak_terlambat(): void
    {
        $this->assertSame(0, $this->hari('2026-11-10', '2026-11-10'));
        $this->assertSame(0, $this->hari('2026-11-10', '2026-11-05'));
    }

    public function test_terlambat_dihitung_per_hari(): void
    {
        $this->assertSame(2, $this->hari('2026-11-10', '2026-11-12'));
    }

    public function test_toleransi_mengurangi_hari_terlambat(): void
    {
        $this->assertSame(0, $this->hari('2026-11-10', '2026-11-12', 2));
        $this->assertSame(4, $this->hari('2026-11-10', '2026-11-15', 1));
    }

    public function test_denda_tarif_kali_hari(): void
    {
        $this->assertSame(6000, DendaCalculator::denda(3, 2000, 50000));
        $this->assertSame(0, DendaCalculator::denda(0, 2000, 50000));
    }

    public function test_denda_dibatasi_denda_maksimal(): void
    {
        $this->assertSame(50000, DendaCalculator::denda(83, 1000, 50000));
    }
}
