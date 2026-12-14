<?php

namespace App\Http\Controllers;

use App\Models\AppNotification;
use App\Models\AssistanceRequest;
use App\Models\Booking;
use App\Models\ComplaintAttachment;
use App\Models\ComplaintTicket;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class AdminApiController extends Controller
{
    public function me(): JsonResponse
    {
        return response()->json(['is_admin' => true]);
    }

    public function data(): JsonResponse
    {
        $today = now('Asia/Jakarta')->toDateString();

        return response()->json([
            'summary' => [
                'assistance' => AssistanceRequest::where('status', 'processing')->count(),
                'complaints' => ComplaintTicket::where('status', 'processing')->count(),
                'flights' => Booking::whereDate('flight_date', '>=', $today)->count(),
                'users' => User::where('is_admin', false)->count(),
            ],
            'assistance' => AssistanceRequest::with('user')
                ->orderByDesc('id')->limit(100)->get()
                ->map(fn (AssistanceRequest $item) => [
                    'id' => $item->id,
                    'title' => $item->title,
                    'location' => $item->location,
                    'note' => $item->note,
                    'status' => $item->status,
                    'user' => $item->user?->name,
                ])->values(),
            'complaints' => ComplaintTicket::with('user', 'attachments')
                ->orderByDesc('id')->limit(100)->get()
                ->map(fn (ComplaintTicket $item) => [
                    'id' => $item->id,
                    'code' => $item->code,
                    'title' => $item->title,
                    'category' => $item->category,
                    'description' => $item->description,
                    'status' => $item->status,
                    'attachments' => $item->attachments->map(fn ($file) => [
                        'id' => $file->id,
                        'name' => $file->original_name,
                        'mime' => $file->mime,
                        'size' => $file->size,
                    ])->values(),
                    'user' => $item->user?->name,
                ])->values(),
            'flights' => Booking::with('user')
                ->orderByDesc('flight_date')->orderByDesc('id')->limit(100)->get()
                ->map(fn (Booking $item) => [
                    'id' => $item->id,
                    'flight' => "{$item->airline} {$item->flight_number}",
                    'route' => "{$item->from_code} → {$item->to_code}",
                    'date' => $item->flight_date->format('d/m/Y'),
                    'time' => $item->depart_time,
                    'terminal' => $item->terminal,
                    'gate' => $item->gate,
                    'aircraft' => $item->aircraft,
                    'user' => $item->user?->name,
                ])->values(),
        ]);
    }

    public function assistanceDone(AssistanceRequest $assistanceRequest): JsonResponse
    {
        if ($assistanceRequest->status !== 'done') {
            $assistanceRequest->update(['status' => 'done']);

            $this->notify(
                $assistanceRequest->user_id,
                'assistance',
                'Permintaan bantuan selesai',
                "Permintaan {$assistanceRequest->title} di {$assistanceRequest->location} sudah selesai ditangani."
            );
        }

        return response()->json(['message' => 'OK']);
    }

    public function complaintDone(ComplaintTicket $complaintTicket): JsonResponse
    {
        if ($complaintTicket->status !== 'done') {
            $complaintTicket->update(['status' => 'done']);

            $this->notify(
                $complaintTicket->user_id,
                'complaint',
                'Keluhan selesai',
                "Tiket {$complaintTicket->code} ({$complaintTicket->title}) sudah ditandai selesai."
            );
        }

        return response()->json(['message' => 'OK']);
    }

    public function flightUpdate(Request $request, Booking $booking): JsonResponse
    {
        $data = $request->validate([
            'terminal' => ['nullable', 'string', 'max:10'],
            'gate' => ['nullable', 'string', 'max:10'],
            'aircraft' => ['nullable', 'string', 'max:100'],
        ]);

        $oldGate = $booking->gate;

        $booking->update([
            'terminal' => $this->clean($data['terminal'] ?? null),
            'gate' => $this->clean($data['gate'] ?? null),
            'aircraft' => $this->clean($data['aircraft'] ?? null),
        ]);

        if ($booking->gate && $booking->gate !== $oldGate) {
            $terminal = $booking->terminal ? ", Terminal {$booking->terminal}" : '';

            $this->notify(
                $booking->user_id,
                'flight',
                'Gate diumumkan',
                "Penerbangan {$booking->flight_number} {$booking->from_code} → {$booking->to_code}: Gate {$booking->gate}{$terminal}."
            );
        }

        return response()->json(['message' => 'OK']);
    }

    public function attachment(ComplaintAttachment $attachment)
    {
        $disk = Storage::disk();

        abort_unless($disk->exists($attachment->path), 404, 'File tidak ditemukan.');

        return $disk->response($attachment->path, $attachment->original_name, [
            'Content-Type' => $attachment->mime ?: 'application/octet-stream',
            'X-Content-Type-Options' => 'nosniff',
        ]);
    }

    private function clean(?string $value): ?string
    {
        $text = trim((string) $value);

        return $text === '' ? null : $text;
    }

    private function notify(int $userId, string $type, string $title, string $message): void
    {
        AppNotification::create([
            'user_id' => $userId,
            'type' => $type,
            'title' => $title,
            'message' => $message,
        ]);
    }
}