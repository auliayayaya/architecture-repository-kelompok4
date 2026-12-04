<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

class User extends Authenticatable
{
    use Notifiable;

    protected $table = 'users';

    protected $fillable = ['id_peran', 'name', 'email', 'no_hp', 'password', 'aktif'];

    protected $hidden = ['password', 'remember_token'];

    protected function casts(): array
    {
        return [
            'password' => 'hashed',
            'aktif' => 'boolean',
        ];
    }

    public function peran(): BelongsTo
    {
        return $this->belongsTo(Peran::class, 'id_peran', 'id_peran');
    }

    public function anggota(): HasOne
    {
        return $this->hasOne(Anggota::class, 'id_user', 'id');
    }

    public function kodePeran(): string
    {
        return $this->peran?->kode_peran ?? '';
    }

    public function adalah(string ...$kode): bool
    {
        return in_array($this->kodePeran(), $kode, true);
    }

    public function isAdmin(): bool
    {
        return $this->adalah('ADMIN');
    }

    public function isKepala(): bool
    {
        return $this->adalah('KEPALA');
    }

    public function isSiswa(): bool
    {
        return $this->adalah('SISWA');
    }

    public function inisial(): string
    {
        return mb_strtoupper(mb_substr($this->name, 0, 1));
    }
}
