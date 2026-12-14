@extends('admin.layout')

@section('title', 'Permintaan Bantuan')

@section('content')
    <h1>Permintaan Bantuan</h1>

    <div class="filters">
        <a href="{{ route('admin.assistance') }}" class="{{ $status ? '' : 'active' }}">Semua</a>
        <a href="{{ route('admin.assistance', ['status' => 'processing']) }}" class="{{ $status === 'processing' ? 'active' : '' }}">Diproses</a>
        <a href="{{ route('admin.assistance', ['status' => 'done']) }}" class="{{ $status === 'done' ? 'active' : '' }}">Selesai</a>
    </div>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Waktu</th>
                    <th>Pengguna</th>
                    <th>Jenis</th>
                    <th>Lokasi</th>
                    <th>Catatan</th>
                    <th>Status</th>
                    <th></th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $item)
                    <tr>
                        <td class="muted">{{ $item->created_at->timezone('Asia/Jakarta')->format('d/m/Y H:i') }}</td>
                        <td>{{ $item->user?->name }}<br><span class="muted">{{ $item->user?->email }}</span></td>
                        <td>{{ $item->title }}</td>
                        <td>{{ $item->location }}</td>
                        <td>{{ $item->note ?: '-' }}</td>
                        <td>
                            <span class="badge {{ $item->status === 'done' ? 'ok' : 'wait' }}">
                                {{ $item->status === 'done' ? 'Selesai' : 'Diproses' }}
                            </span>
                        </td>
                        <td>
                            @if ($item->status !== 'done')
                                <form method="POST" action="{{ route('admin.assistance.done', $item) }}">
                                    @csrf
                                    <button class="btn" type="submit">Tandai Selesai</button>
                                </form>
                            @endif
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="7" class="muted">Belum ada permintaan bantuan.</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
@endsection