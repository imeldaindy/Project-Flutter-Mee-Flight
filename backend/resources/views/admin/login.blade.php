@extends('admin.layout')

@section('title', 'Masuk Petugas')

@section('content')
    <div class="panel" style="max-width: 400px; margin: 60px auto;">
        <h1>Masuk Petugas</h1>
        <p class="muted">Hanya untuk akun yang sudah ditandai sebagai admin.</p>

        <form method="POST" action="{{ route('admin.login.submit') }}">
            @csrf
            <p>
                <label for="email">Email</label><br>
                <input id="email" type="email" name="email" value="{{ old('email') }}" required autofocus>
            </p>
            <p>
                <label for="password">Kata sandi</label><br>
                <input id="password" type="password" name="password" required>
            </p>
            @error('email')
                <div class="error">{{ $message }}</div>
            @enderror
            <p><button class="btn" type="submit">Masuk</button></p>
        </form>
    </div>
@endsection