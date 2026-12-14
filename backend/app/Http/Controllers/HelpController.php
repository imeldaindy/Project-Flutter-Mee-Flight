<?php

namespace App\Http\Controllers;

use App\Models\AssistanceRequest;
use App\Models\ComplaintAttachment;
use App\Models\ComplaintTicket;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class HelpController extends Controller
{
    // Harus sama dengan assistanceTypes dan complaintCategories di aplikasi Flutter.
    private const ASSISTANCE_TITLES = [
        'Kursi roda',
        'Bantuan Lansia',
        'Bantuan Ibu hamil',
        'Pendamping anak',
        'Bantuan Disabilitas',
        'Bantuan lainnya',
    ];

    private const COMPLAINT_CATEGORIES = [
        'Bagasi',
        'Check-in',
        'Pembayaran',
        'Bantuan khusus',
        'Aplikasi',
        'Lainnya',
    ];

    // Tiket pertama menjadi HC-0022 (HC-0021 adalah contoh di desain).
    private const TICKET_NUMBER_OFFSET = 21;

    public function assistanceIndex(Request $request): JsonResponse
    {
        $items = AssistanceRequest::where('user_id', $request->user()->id)
            ->orderByDesc('id')
            ->get();

        return response()->json([
            'requests' => $items
                ->map(fn (AssistanceRequest $item) => $this->assistanceData($item))
                ->values(),
        ]);
    }

    public function assistanceStore(Request $request): JsonResponse
    {
        $data = $request->validate([
            'title' => ['required', Rule::in(self::ASSISTANCE_TITLES)],
            'location' => ['required', 'string', 'max:255'],
            'note' => ['nullable', 'string', 'max:1000'],
        ], $this->messages(), $this->attributes());

        $item = AssistanceRequest::create($data + [
            'user_id' => $request->user()->id,
            'status' => 'processing',
        ]);

        return response()->json([
            'assistance' => $this->assistanceData($item),
        ], 201);
    }

    public function complaintIndex(Request $request): JsonResponse
    {
        $tickets = ComplaintTicket::with('attachments')
            ->where('user_id', $request->user()->id)
            ->orderByDesc('id')
            ->get();

        return response()->json([
            'tickets' => $tickets
                ->map(fn (ComplaintTicket $ticket) => $this->ticketData($ticket))
                ->values(),
        ]);
    }

    public function complaintStore(Request $request): JsonResponse
    {
        $request->merge([
            'booking_code' => strtoupper(trim((string) $request->input('booking_code'))),
        ]);

        $data = $request->validate([
            'category' => ['required', Rule::in(self::COMPLAINT_CATEGORIES)],
            'title' => ['required', 'string', 'max:255'],
            'booking_code' => ['nullable', 'string', 'max:10'],
            'description' => ['required', 'string', 'max:5000'],
            'attachments' => ['nullable', 'array', 'max:3'],
            'attachments.*' => ['file', 'mimes:jpg,jpeg,png,pdf', 'max:5120'],
        ], $this->messages(), $this->attributes());

        $user = $request->user();

        $ticket = DB::transaction(function () use ($request, $data, $user) {
            $ticket = ComplaintTicket::create([
                'user_id' => $user->id,
                'title' => $data['title'],
                'category' => $data['category'],
                'booking_code' => $data['booking_code'] ?? null,
                'description' => $data['description'],
                'status' => 'processing',
            ]);

            $ticket->update([
                'code' => 'HC-' . str_pad(
                    (string) ($ticket->id + self::TICKET_NUMBER_OFFSET),
                    4,
                    '0',
                    STR_PAD_LEFT
                ),
            ]);

            foreach ($request->file('attachments', []) as $file) {
                $size = $file->getSize();
                $mime = $file->getClientMimeType();
                $name = $file->getClientOriginalName();
                $path = $file->store("complaints/{$ticket->id}");

                $ticket->attachments()->create([
                    'original_name' => $name,
                    'path' => $path,
                    'mime' => $mime,
                    'size' => $size,
                ]);
            }

            return $ticket;
        });

        return response()->json([
            'ticket' => $this->ticketData($ticket->load('attachments')),
        ], 201);
    }

    private function wib($time): string
    {
        return $time->copy()->timezone('Asia/Jakarta')->toIso8601String();
    }

    private function assistanceData(AssistanceRequest $item): array
    {
        return [
            'id' => $item->id,
            'title' => $item->title,
            'location' => $item->location,
            'note' => $item->note,
            'status' => $item->status,
            'created_at' => $this->wib($item->created_at),
        ];
    }

    private function ticketData(ComplaintTicket $ticket): array
    {
        return [
            'id' => $ticket->id,
            'code' => $ticket->code,
            'title' => $ticket->title,
            'category' => $ticket->category,
            'booking_code' => $ticket->booking_code,
            'description' => $ticket->description,
            'status' => $ticket->status,
            'created_at' => $this->wib($ticket->created_at),
            'attachments' => $ticket->attachments
                ->map(fn (ComplaintAttachment $file) => [
                    'id' => $file->id,
                    'name' => $file->original_name,
                    'size' => $file->size,
                    'mime' => $file->mime,
                ])
                ->values(),
        ];
    }

    private function messages(): array
    {
        return [
            'required' => ':attribute wajib diisi.',
            'string' => ':attribute tidak valid.',
            'max' => ':attribute terlalu panjang.',
            'in' => ':attribute tidak valid.',
            'attachments.max' => 'Maksimal 3 lampiran.',
            'attachments.*.mimes' => 'Lampiran harus berupa JPG, PNG, atau PDF.',
            'attachments.*.max' => 'Ukuran tiap lampiran maksimal 5 MB.',
            'attachments.*.uploaded' => 'Lampiran gagal diunggah. Periksa batas ukuran unggah di server.',
            'attachments.*.file' => 'Lampiran tidak valid.',
        ];
    }

    private function attributes(): array
    {
        return [
            'title' => 'Judul',
            'location' => 'Lokasi',
            'note' => 'Catatan',
            'category' => 'Kategori',
            'booking_code' => 'Nomor booking',
            'description' => 'Deskripsi',
        ];
    }
}