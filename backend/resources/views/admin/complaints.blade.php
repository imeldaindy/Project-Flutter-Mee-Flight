@extends('admin.layout')

@section('title', 'Tiket Keluhan')

@section('content')
    <h1>Tiket Keluhan</h1>

    <div class="filters">
        <a href="{{ route('admin.complaints') }}" class="{{ $status ? '' : 'active' }}">Semua</a>
        <a href="{{ route('admin.complaints', ['status' => 'processing']) }}" class="{{ $status === 'processing' ? 'active' : '' }}">Diproses</a>
        <a href="{{ route('admin.complaints', ['status' => 'done']) }}" class="{{ $status === 'done' ? 'active' : '' }}">Selesai</a>
    </div>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Tiket</th>
                    <th>Waktu</th>
                    <th>Pengguna</th>
                    <th>Kategori</th>
                    <th>Judul</th>
                    <th>Lampiran</th>
                    <th>Status</th>
                    <th></th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $item)
                    <tr>
                        <td><strong>{{ $item->code }}</strong></td>
                        <td class="muted">{{ $item->created_at->timezone('Asia/Jakarta')->format('d/m/Y H:i') }}</td>
                        <td>{{ $item->user?->name }}<br><span class="muted">{{ $item->user?->email }}</span></td>
                        <td>{{ $item->category }}</td>
                        <td>{{ $item->title }}</td>
                        <td>{{ $item->attachments_count > 0 ? $item->attachments_count . ' lampiran' : '-' }}</td>
                        <td>
                            <span class="badge {{ $item->status === 'done' ? 'ok' : 'wait' }}">
                                {{ $item->status === 'done' ? 'Selesai' : 'Diproses' }}
                            </span>
                        </td>
                        <td><a class="btn light" href="{{ route('admin.complaints.show', $item) }}">Detail</a></td>
                    </tr>
                @empty
                    <tr><td colspan="8" class="muted">Belum ada tiket keluhan.</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
@endsection