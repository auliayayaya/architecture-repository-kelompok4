<?php

namespace App\Http\Controllers;

use App\Models\Kategori;

class KategoriController extends MasterController
{
    protected function config(): array
    {
        return [
            'model' => Kategori::class,
            'route' => 'kategori',
            'judul' => 'Data Kategori Buku',
            'tunggal' => 'Kategori',
            'icon' => 'tag',
            'deskripsi' => 'Kelompok mata pelajaran beserta kode klasifikasi DDC.',
            'search' => ['kode_kategori', 'nama_kategori', 'kode_klasifikasi'],
            'order' => ['nama_kategori' => 'asc'],
            'withCount' => ['buku'],
            'columns' => [
                ['label' => 'Kode', 'value' => fn ($r) => $r->kode_kategori],
                ['label' => 'Nama kategori', 'value' => fn ($r) => $r->nama_kategori, 'strong' => true],
                ['label' => 'Klasifikasi DDC', 'value' => fn ($r) => $r->kode_klasifikasi ?: '-'],
                ['label' => 'Rak', 'value' => fn ($r) => $r->rak ?: '-'],  
                ['label' => 'Judul buku', 'value' => fn ($r) => $r->buku_count],
            ],
            'fields' => [
                ['name' => 'kode_kategori', 'label' => 'Kode kategori', 'type' => 'text', 'rules' => 'required|string|max:20', 'unique' => true, 'hint' => 'Contoh: KTG001'],
                ['name' => 'nama_kategori', 'label' => 'Nama kategori', 'type' => 'text', 'rules' => 'required|string|max:100', 'unique' => true],
                ['name' => 'kode_klasifikasi', 'label' => 'Kode klasifikasi (DDC)', 'type' => 'text', 'rules' => 'nullable|string|max:20', 'hint' => 'Contoh: 510 untuk Matematika'],
                ['name' => 'rak', 'label' => 'Rak', 'type' => 'text', 'rules' => 'nullable|string|max:30', 'hint' => 'Lokasi rak semua buku di kategori ini. Contoh: Rak 500'],
                ['name' => 'keterangan', 'label' => 'Keterangan', 'type' => 'textarea', 'rules' => 'nullable|string|max:500'],
            ],
        ];
    }
}
