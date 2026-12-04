<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Pengarang extends BaseModel
{
    protected $table = 'pengarang';
    protected $primaryKey = 'id_pengarang';
    protected $fillable = ['nama_pengarang'];

    public function buku(): BelongsToMany
    {
        return $this->belongsToMany(Buku::class, 'buku_pengarang', 'id_pengarang', 'id_buku')->withPivot('urutan');
    }
}
