@props(['name', 'label', 'type' => 'text', 'value' => null, 'hint' => null, 'required' => false])
<div {{ $attributes->only('class')->class(['field']) }}>
    <label for="f-{{ $name }}">{{ $label }}@if ($required) <span aria-hidden="true">*</span>@endif</label>
    @if ($type === 'textarea')
        <textarea id="f-{{ $name }}" name="{{ $name }}" class="input @error($name) salah @enderror" @required($required) {{ $attributes->except('class') }}>{{ $value }}</textarea>
    @else
        <input id="f-{{ $name }}" type="{{ $type }}" name="{{ $name }}" value="{{ $value }}" class="input @error($name) salah @enderror" @required($required) {{ $attributes->except('class') }}>
    @endif
    @if ($hint)<span class="hint">{{ $hint }}</span>@endif
    @error($name)<span class="galat">{{ $message }}</span>@enderror
</div>
