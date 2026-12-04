<?php

namespace App\Http\Controllers;

use App\Models\Penerbit;

class PenerbitController extends MasterController
{
    protected function config(): array
    {
        return [
            'model' => Penerbit::class,
            'route' => 'penerbit',
            'judul' => 'Data Penerbit',
            'tunggal' => 'Penerbit',
            'icon' => 'layers',
            'deskripsi' => 'Penerbit buku yang ada di koleksi perpustakaan.',
            'search' => ['nama_penerbit', 'kota'],
            'order' => ['nama_penerbit' => 'asc'],
            'withCount' => ['buku'],
            'columns' => [
                ['label' => 'Nama penerbit', 'value' => fn ($r) => $r->nama_penerbit, 'strong' => true],
                ['label' => 'Kota', 'value' => fn ($r) => $r->kota ?: '-'],
                ['label' => 'Judul buku', 'value' => fn ($r) => $r->buku_count],
            ],
            'fields' => [
                ['name' => 'nama_penerbit', 'label' => 'Nama penerbit', 'type' => 'text', 'rules' => 'required|string|max:150', 'unique' => true],
                ['name' => 'kota', 'label' => 'Kota', 'type' => 'text', 'rules' => 'nullable|string|max:80'],
            ],
        ];
    }
}
