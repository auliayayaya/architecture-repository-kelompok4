<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

class Peran extends BaseModel
{
    protected $table = 'peran';
    protected $primaryKey = 'id_peran';
    protected $fillable = ['kode_peran', 'nama_peran'];

    public function users(): HasMany
    {
        return $this->hasMany(User::class, 'id_peran', 'id_peran');
    }
}
