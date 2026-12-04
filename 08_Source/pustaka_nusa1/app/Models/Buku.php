<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Str;

class Buku extends BaseModel
{
    protected $table = 'buku';
    protected $primaryKey = 'id_buku';
    protected $fillable = [
        'id_kategori', 'id_penerbit', 'id_jenis_koleksi', 'judul', 'isbn', 'nomor_panggil',
        'tahun_terbit', 'jumlah_halaman', 'bahasa', 'cover', 'sinopsis',
    ];

    public function kategori(): BelongsTo
    {
        return $this->belongsTo(Kategori::class, 'id_kategori', 'id_kategori');
    }

    public function penerbit(): BelongsTo
    {
        return $this->belongsTo(Penerbit::class, 'id_penerbit', 'id_penerbit');
    }

    public function jenisKoleksi(): BelongsTo
    {
        return $this->belongsTo(JenisKoleksi::class, 'id_jenis_koleksi', 'id_jenis_koleksi');
    }

    public function pengarang(): BelongsToMany
    {
        return $this->belongsToMany(Pengarang::class, 'buku_pengarang', 'id_buku', 'id_pengarang')
            ->withPivot('urutan')
            ->orderBy('buku_pengarang.urutan');
    }

    public function eksemplar(): HasMany
    {
        return $this->hasMany(Eksemplar::class, 'id_buku', 'id_buku');
    }

    /** Nama pengarang digabung, urut sesuai buku_pengarang.urutan. */
    public function namaPengarang(string $pemisah = ', '): string
    {
        return $this->pengarang->pluck('nama_pengarang')->implode($pemisah) ?: '-';
    }

    public function coverUrl(): ?string
    {
        if (! $this->cover) {
            return null;
        }

        return Str::startsWith($this->cover, ['http://', 'https://']) ? $this->cover : asset('storage/'.$this->cover);
    }

    /** Pencarian katalog: judul, ISBN, sinopsis, pengarang, penerbit. */
    public function scopeCari(Builder $query, ?string $kata): Builder
    {
        if (! $kata) {
            return $query;
        }

        return $query->where(function (Builder $q) use ($kata) {
            $q->where('judul', 'like', "%{$kata}%")
                ->orWhere('isbn', 'like', "%{$kata}%")
                ->orWhere('sinopsis', 'like', "%{$kata}%")
                ->orWhereHas('pengarang', fn ($p) => $p->where('nama_pengarang', 'like', "%{$kata}%"))
                ->orWhereHas('penerbit', fn ($p) => $p->where('nama_penerbit', 'like', "%{$kata}%"));
        });
    }

    /** Tambahkan jumlah_eksemplar & jumlah_tersedia (stok dihitung, bukan disimpan). */
    public function scopeDenganStok(Builder $query): Builder
    {
        return $query->withCount([
            'eksemplar as jumlah_eksemplar',
            'eksemplar as jumlah_tersedia' => fn ($q) => $q->where('status', 'Tersedia'),
        ]);
    }
}
