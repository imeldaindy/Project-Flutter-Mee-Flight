@extends('admin.layout')

@section('title', 'Tiket ' . $ticket->code)

@section('content')
    <p><a href="{{ route('admin.complaints') }}">&larr; Kembali ke daftar</a></p>

    <h1>{{ $ticket->code }} · {{ $ticket->title }}</h1>

    <div class="panel">
        <p>
            <span class="badge {{ $ticket->status === 'done' ? 'ok' : 'wait' }}">
                {{ $ticket->status === 'done' ? 'Selesai' : 'Diproses' }}
            </span>
        </p>
        <p class="muted">
            Kategori: {{ $ticket->category }}
            · Nomor booking: {{ $ticket->booking_code ?: '-' }}
            · Dikirim {{ $ticket->created_at->timezone('Asia/Jakarta')->format('d/m/Y H:i') }} WIB
        </p>
        <p class="muted">Pengguna: {{ $ticket->user?->name }} ({{ $ticket->user?->email }})</p>

        <h3>Deskripsi</h3>
        <p style="white-space: pre-line;">{{ $ticket->description }}</p>

        @if ($ticket->status !== 'done')
            <form method="POST" action="{{ route('admin.complaints.done', $ticket) }}">
                @csrf
                <button class="btn" type="submit">Tandai Selesai</button>
            </form>
        @endif
    </div>

    <div class="panel">
        <h3>Lampiran ({{ $ticket->attachments->count() }})</h3>

        @forelse ($ticket->attachments as $file)
            <div class="file">
                @if (str_starts_with((string) $file->mime, 'image/'))
                    <a href="{{ route('admin.attachment', $file) }}" target="_blank">
                        <img class="thumb" src="{{ route('admin.attachment', $file) }}" alt="{{ $file->original_name }}">
                    </a>
                    <p class="muted">
                        {{ $file->original_name }} · {{ number_format($file->size / 1024, 0, ',', '.') }} KB<br>
                        <a href="{{ route('admin.attachment', ['attachment' => $file, 'unduh' => 1]) }}">Unduh</a>
                    </p>
                @else
                    <div class="file-card">
                        <strong>{{ $file->original_name }}</strong>
                        <p class="muted">PDF · {{ number_format($file->size / 1024, 0, ',', '.') }} KB</p>
                        <a class="btn" href="{{ route('admin.attachment', $file) }}" target="_blank">Buka</a>
                        <a class="btn light" href="{{ route('admin.attachment', ['attachment' => $file, 'unduh' => 1]) }}">Unduh</a>
                    </div>
                @endif
            </div>
        @empty
            <p class="muted">Tidak ada lampiran.</p>
        @endforelse
    </div>
@endsection