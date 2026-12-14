@extends('admin.layout')

@section('title', 'Ringkasan')

@section('content')
    <h1>Ringkasan</h1>

    <div class="cards">
        <a class="card" href="{{ route('admin.assistance', ['status' => 'processing']) }}">
            <span class="num">{{ $assistance }}</span>
            <span class="label">Permintaan bantuan diproses</span>
        </a>
        <a class="card" href="{{ route('admin.complaints', ['status' => 'processing']) }}">
            <span class="num">{{ $complaints }}</span>
            <span class="label">Tiket keluhan diproses</span>
        </a>
        <a class="card" href="{{ route('admin.flights') }}">
            <span class="num">{{ $flights }}</span>
            <span class="label">Penerbangan akan datang</span>
        </a>
        <div class="card">
            <span class="num">{{ $users }}</span>
            <span class="label">Pengguna terdaftar</span>
        </div>
    </div>
@endsection