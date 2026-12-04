<?php

namespace App\Http\Controllers;

use App\Models\AuditLog;
use Illuminate\Database\QueryException;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * Induk CRUD untuk tabel master sederhana. Tiap turunan hanya mendeklarasikan
 * konfigurasi (model, kolom tabel, field form); tampilan memakai master.index / master.form.
 *
 * Field: name, label, type (text|textarea|number|date|checkbox|select),
 *        rules, unique (bool), options (untuk select), hint.
 */
abstract class MasterController extends Controller
{
    abstract protected function config(): array;

    protected function rules(?int $id): array
    {
        $c = $this->config();
        $model = new $c['model'];
        $rules = [];

        foreach ($c['fields'] as $f) {
            $r = $f['type'] === 'checkbox' ? ['nullable', 'boolean'] : explode('|', $f['rules'] ?? 'nullable');
            if (! empty($f['unique'])) {
                $r[] = Rule::unique($model->getTable(), $f['name'])->ignore($id, $model->getKeyName());
            }
            $rules[$f['name']] = $r;
        }

        return $rules;
    }

    protected function beforeSave(array $data, bool $baru): array
    {
        return $data;
    }

    protected function afterSave($model): void
    {
    }

    protected function extraQuery($query)
    {
        return $query;
    }

    public function index(Request $request)
    {
        $c = $this->config();
        $query = $c['model']::query();

        if (! empty($c['with'])) {
            $query->with($c['with']);
        }
        if (! empty($c['withCount'])) {
            $query->withCount($c['withCount']);
        }
        if ($k = $request->query('q')) {
            $query->where(function ($w) use ($c, $k) {
                foreach ($c['search'] as $kolom) {
                    $w->orWhere($kolom, 'like', "%{$k}%");
                }
            });
        }
        $this->extraQuery($query);
        foreach ((array) $c['order'] as $kolom => $arah) {
            $query->orderBy($kolom, $arah);
        }

        return view('master.index', [
            'c' => $c,
            'rows' => $query->paginate(15)->withQueryString(),
        ]);
    }

    public function create()
    {
        $c = $this->config();

        return view('master.form', ['c' => $c, 'row' => new $c['model']($c['default'] ?? [])]);
    }

    public function store(Request $request)
    {
        $c = $this->config();
        $data = $this->bersihkan($request->validate($this->rules(null)), $request);
        $row = $c['model']::create($this->beforeSave($data, true));
        $this->afterSave($row);

        AuditLog::catat('tambah', $row->getTable(), $row->getKey(), 'Menambah '.$c['tunggal']);

        return redirect()->route($c['route'].'.index')->with('sukses', $c['tunggal'].' berhasil ditambahkan.');
    }

    public function edit($id)
    {
        $c = $this->config();

        return view('master.form', ['c' => $c, 'row' => $c['model']::findOrFail($id)]);
    }

    public function update(Request $request, $id)
    {
        $c = $this->config();
        $row = $c['model']::findOrFail($id);
        $data = $this->bersihkan($request->validate($this->rules((int) $id)), $request);
        $row->update($this->beforeSave($data, false));
        $this->afterSave($row);

        AuditLog::catat('ubah', $row->getTable(), $row->getKey(), 'Mengubah '.$c['tunggal']);

        return redirect()->route($c['route'].'.index')->with('sukses', $c['tunggal'].' berhasil diperbarui.');
    }

    public function destroy($id)
    {
        $c = $this->config();
        $row = $c['model']::findOrFail($id);

        try {
            $row->delete();
        } catch (QueryException) {
            return back()->with('galat', $c['tunggal'].' ini masih dipakai data lain sehingga tidak bisa dihapus.');
        }

        AuditLog::catat('hapus', $row->getTable(), $row->getKey(), 'Menghapus '.$c['tunggal']);

        return redirect()->route($c['route'].'.index')->with('sukses', $c['tunggal'].' berhasil dihapus.');
    }

    private function bersihkan(array $data, Request $request): array
    {
        foreach ($this->config()['fields'] as $f) {
            if ($f['type'] === 'checkbox') {
                $data[$f['name']] = $request->boolean($f['name']);
            }
        }

        return $data;
    }
}
