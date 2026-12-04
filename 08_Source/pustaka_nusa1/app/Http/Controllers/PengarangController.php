<?php

namespace App\Http\Controllers;

use App\Models\Pengarang;

class PengarangController extends MasterController
{
    protected function config(): array
    {
        return [
            'model' => Pengarang::class,
            'route' => 'pengarang',
            'judul' => 'Data Pengarang',
            'tunggal' => 'Pengarang',
            'icon' => 'user',
            'deskripsi' => 'Satu buku boleh punya banyak pengarang; urutannya diatur di form buku.',
            'search' => ['nama_pengarang'],
            'order' => ['nama_pengarang' => 'asc'],
            'withCount' => ['buku'],
            'columns' => [
                ['label' => 'Nama pengarang', 'value' => fn ($r) => $r->nama_pengarang, 'strong' => true],
                ['label' => 'Judul buku', 'value' => fn ($r) => $r->buku_count],
            ],
            'fields' => [
                ['name' => 'nama_pengarang', 'label' => 'Nama pengarang', 'type' => 'text', 'rules' => 'required|string|max:150', 'unique' => true],
            ],
        ];
    }
}
