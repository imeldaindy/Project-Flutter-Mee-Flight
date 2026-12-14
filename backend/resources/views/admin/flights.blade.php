@extends('admin.layout')

@section('title', 'Penerbangan')

@section('content')
    <h1>Penerbangan</h1>
    <p class="muted">Mengisi gate akan mengirim notifikasi "Gate diumumkan" ke pemilik penerbangan. Kolom yang dikosongkan diisi ulang otomatis oleh sistem (simulasi).</p>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Penerbangan</th>
                    <th>Tanggal</th>
                    <th>Pengguna</th>
                    <th>Terminal · Gate · Pesawat</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($bookings as $booking)
                    <tr>
                        <td>
                            <strong>{{ $booking->airline }} {{ $booking->flight_number }}</strong><br>
                            <span class="muted">{{ $booking->from_code }} → {{ $booking->to_code }} · {{ $booking->code }}</span>
                        </td>
                        <td>{{ $booking->flight_date->format('d/m/Y') }}<br><span class="muted">{{ $booking->depart_time }}</span></td>
                        <td>{{ $booking->user?->name }}<br><span class="muted">{{ $booking->user?->email }}</span></td>
                        <td>
                            <form class="row-form" method="POST" action="{{ route('admin.flights.update', $booking) }}">
                                @csrf
                                <input type="text" name="terminal" value="{{ $booking->terminal }}" placeholder="Terminal" maxlength="10">
                                <input type="text" name="gate" value="{{ $booking->gate }}" placeholder="Gate" maxlength="10">
                                <input class="wide" type="text" name="aircraft" value="{{ $booking->aircraft }}" placeholder="Pesawat" maxlength="100">
                                <button class="btn" type="submit">Simpan</button>
                            </form>
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="4" class="muted">Belum ada penerbangan.</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
@endsection