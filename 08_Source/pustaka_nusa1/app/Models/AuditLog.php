<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\Auth;

class AuditLog extends BaseModel
{
    const UPDATED_AT = null;

    protected $table = 'audit_log';
    protected $primaryKey = 'id_audit_log';
    protected $fillable = ['id_user', 'aksi', 'nama_tabel', 'id_data', 'keterangan', 'ip_address'];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id_user', 'id');
    }

    /** Catat satu aktivitas. Tidak pernah melempar error agar tidak mengganggu proses utama. */
    public static function catat(string $aksi, ?string $tabel = null, $idData = null, ?string $keterangan = null, ?int $idUser = null): void
    {
        try {
            static::create([
                'id_user' => $idUser ?? Auth::id(),
                'aksi' => $aksi,
                'nama_tabel' => $tabel,
                'id_data' => $idData !== null ? (string) $idData : null,
                'keterangan' => $keterangan ? mb_substr($keterangan, 0, 250) : null,
                'ip_address' => request()?->ip(),
            ]);
        } catch (\Throwable) {
            // diabaikan
        }
    }
}
