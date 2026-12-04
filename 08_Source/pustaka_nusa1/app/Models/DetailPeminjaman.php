<?php

namespace App\Models;

use App\Services\DendaCalculator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;

class DetailPeminjaman extends BaseModel
{
    protected $table = 'detail_peminjaman';
    protected $primaryKey = 'id_detail_peminjaman';
    protected $fillable = ['id_peminjaman', 'id_eksemplar', 'id_aturan_sirkulasi', 'tanggal_jatuh_tempo'];

    protected function casts(): array
    {
        return ['tanggal_jatuh_tempo' => 'date'];
    }

    public function peminjaman(): BelongsTo
    {
        return $this->belongsTo(Peminjaman::class, 'id_peminjaman', 'id_peminjaman');
    }

    public function eksemplar(): BelongsTo
    {
        return $this->belongsTo(Eksemplar::class, 'id_eksemplar', 'id_eksemplar');
    }

    public function aturan(): BelongsTo
    {
        return $this->belongsTo(AturanSirkulasi::class, 'id_aturan_sirkulasi', 'id_aturan_sirkulasi');
    }

    public function pengembalian(): HasOne
    {
        return $this->hasOne(Pengembalian::class, 'id_detail_peminjaman', 'id_detail_peminjaman');
    }

    /** Belum dikembalikan. */
    public function scopeAktif(Builder $query): Builder
    {
        return $query->whereDoesntHave('pengembalian');
    }

    public function scopeSudahKembali(Builder $query): Builder
    {
        return $query->whereHas('pengembalian');
    }

    public function sudahKembali(): bool
    {
        return $this->pengembalian !== null;
    }

    /** Hari terlambat per hari ini (setelah toleransi) untuk pinjaman yang masih aktif. */
    public function hariTerlambatSekarang(): int
    {
        return DendaCalculator::hariTerlambat($this->tanggal_jatuh_tempo, now(), $this->aturan->hari_toleransi);
    }

    /** Estimasi denda keterlambatan per hari ini. */
    public function dendaSekarang(): int
    {
        return DendaCalculator::denda(
            $this->hariTerlambatSekarang(),
            $this->aturan->tarif_denda_per_hari,
            $this->aturan->denda_maksimal
        );
    }
}
