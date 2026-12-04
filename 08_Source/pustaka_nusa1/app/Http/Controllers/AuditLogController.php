<?php

namespace App\Http\Controllers;

use App\Models\AuditLog;
use Illuminate\Http\Request;

class AuditLogController extends Controller
{
    public function index(Request $request)
    {
        $log = AuditLog::with('user')
            ->when($request->query('aksi'), fn ($q, $a) => $q->where('aksi', $a))
            ->when($request->query('q'), fn ($q, $k) => $q->where(
                fn ($w) => $w->where('keterangan', 'like', "%{$k}%")->orWhere('nama_tabel', 'like', "%{$k}%")
                    ->orWhereHas('user', fn ($u) => $u->where('name', 'like', "%{$k}%"))
            ))
            ->orderByDesc('id_audit_log')
            ->paginate(25)->withQueryString();

        return view('audit.index', [
            'log' => $log,
            'aksi' => AuditLog::select('aksi')->distinct()->orderBy('aksi')->pluck('aksi'),
        ]);
    }
}
