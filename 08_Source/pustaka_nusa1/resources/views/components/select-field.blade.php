@props(['name', 'label', 'options' => [], 'value' => null, 'hint' => null, 'required' => false, 'kosong' => null])
<div {{ $attributes->only('class')->class(['field']) }}>
    <label for="f-{{ $name }}">{{ $label }}@if ($required) <span aria-hidden="true">*</span>@endif</label>
    <select id="f-{{ $name }}" name="{{ $name }}" class="input @error($name) salah @enderror" @required($required) {{ $attributes->except('class') }}>
        @if ($kosong !== null)<option value="">{{ $kosong }}</option>@endif
        @foreach ($options as $k => $teks)
            <option value="{{ $k }}" @selected((string) $k === (string) $value)>{{ $teks }}</option>
        @endforeach
        {{ $slot }}
    </select>
    @if ($hint)<span class="hint">{{ $hint }}</span>@endif
    @error($name)<span class="galat">{{ $message }}</span>@enderror
</div>
