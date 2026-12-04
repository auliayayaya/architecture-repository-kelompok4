<?php

namespace App\Http\Controllers;

use App\Models\TahunAjaran;

class TahunAjaranController extends MasterController
{
    protected function config(): array
    {
        return [
            'model' => TahunAjaran::class,
            'route' => 'tahun-ajaran',
            'judul' => 'Data Tahun Ajaran',
            'tunggal' => 'Tahun ajaran',
            'icon' => 'calendar',
            'deskripsi' => 'Hanya satu tahun ajaran yang bisa aktif pada satu waktu.',
            'search' => ['kode_tahun_ajaran'],
            'order' => ['tanggal_mulai' => 'desc'],
            'withCount' => ['kelas', 'keanggotaan'],
            'columns' => [
                ['label' => 'Tahun ajaran', 'value' => fn ($r) => $r->kode_tahun_ajaran, 'strong' => true],
                ['label' => 'Mulai', 'value' => fn ($r) => tgl($r->tanggal_mulai)],
                ['label' => 'Selesai', 'value' => fn ($r) => tgl($r->tanggal_selesai)],
                ['label' => 'Kelas', 'value' => fn ($r) => $r->kelas_count],
                ['label' => 'Anggota', 'value' => fn ($r) => $r->keanggotaan_count],
                ['label' => 'Status', 'badge' => fn ($r) => $r->aktif ? ['ok', 'Aktif'] : ['muted', 'Selesai']],
            ],
            'fields' => [
                ['name' => 'kode_tahun_ajaran', 'label' => 'Kode tahun ajaran', 'type' => 'text', 'rules' => 'required|string|max:20', 'unique' => true, 'hint' => 'Contoh: 2026/2027'],
                ['name' => 'tanggal_mulai', 'label' => 'Tanggal mulai', 'type' => 'date', 'rules' => 'required|date'],
                ['name' => 'tanggal_selesai', 'label' => 'Tanggal selesai', 'type' => 'date', 'rules' => 'required|date|after:tanggal_mulai'],
                ['name' => 'aktif', 'label' => 'Jadikan tahun ajaran aktif', 'type' => 'checkbox'],
            ],
        ];
    }

    protected function afterSave($model): void
    {
        if ($model->aktif) {
            TahunAjaran::where('id_tahun_ajaran', '!=', $model->id_tahun_ajaran)->update(['aktif' => false]);
        }
    }
}
