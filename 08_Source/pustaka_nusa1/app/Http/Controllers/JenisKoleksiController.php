<?php

namespace App\Http\Controllers;

use App\Models\JenisKoleksi;

class JenisKoleksiController extends MasterController
{
    protected function config(): array
    {
        return [
            'model' => JenisKoleksi::class,
            'route' => 'jenis-koleksi',
            'judul' => 'Data Jenis Koleksi',
            'tunggal' => 'Jenis koleksi',
            'icon' => 'folder',
            'deskripsi' => 'Jenis koleksi menentukan apakah buku boleh dibawa pulang atau hanya dibaca di tempat.',
            'search' => ['nama_jenis'],
            'order' => ['nama_jenis' => 'asc'],
            'withCount' => ['buku'],
            'default' => ['dapat_dipinjam' => true],
            'columns' => [
                ['label' => 'Jenis koleksi', 'value' => fn ($r) => $r->nama_jenis, 'strong' => true],
                ['label' => 'Boleh dipinjam', 'badge' => fn ($r) => $r->dapat_dipinjam ? ['ok', 'Ya'] : ['muted', 'Hanya baca di tempat']],
                ['label' => 'Judul buku', 'value' => fn ($r) => $r->buku_count],
            ],
            'fields' => [
                ['name' => 'nama_jenis', 'label' => 'Nama jenis koleksi', 'type' => 'text', 'rules' => 'required|string|max:80', 'unique' => true],
                ['name' => 'dapat_dipinjam', 'label' => 'Boleh dipinjam siswa', 'type' => 'checkbox'],
            ],
        ];
    }
}
