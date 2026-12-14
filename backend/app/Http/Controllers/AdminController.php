<?php

namespace App\Http\Controllers;

use App\Models\AppNotification;
use App\Models\AssistanceRequest;
use App\Models\Booking;
use App\Models\ComplaintAttachment;
use App\Models\ComplaintTicket;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Storage;
use Illuminate\View\View;
use Symfony\Component\HttpFoundation\Response;

class AdminController extends Controller
{
    public function showLogin(): View|RedirectResponse
    {
        if (Auth::check() && Auth::user()->is_admin) {
            return redirect()->route('admin.dashboard');
        }

        return view('admin.login');
    }

    public function login(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required'],
        ]);

        $email = strtolower(trim($data['email']));

        $ok = Auth::attempt([
            'email' => $email,
            'password' => $data['password'],
            'is_admin' => true,
        ]);

        if (! $ok) {
            return back()
                ->withErrors(['email' => 'Email atau kata sandi salah, atau akun ini bukan petugas.'])
                ->onlyInput('email');
        }

        $request->session()->regenerate();

        return redirect()->route('admin.dashboard');
    }

    public function logout(Request $request): RedirectResponse
    {
        Auth::logout();

        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('admin.login');
    }

    public function dashboard(): View
    {
        return view('admin.dashboard', [
            'assistance' => AssistanceRequest::where('status', 'processing')->count(),
            'complaints' => ComplaintTicket::where('status', 'processing')->count(),
            'flights' => Booking::whereDate('flight_date', '>=', now('Asia/Jakarta')->toDateString())->count(),
            'users' => User::where('is_admin', false)->count(),
        ]);
    }

    public function assistanceIndex(Request $request): View
    {
        $status = $request->query('status');

        $items = AssistanceRequest::with('user')
            ->when(
                in_array($status, ['processing', 'done'], true),
                fn ($query) => $query->where('status', $status)
            )
            ->orderByDesc('id')
            ->limit(200)
            ->get();

        return view('admin.assistance', [
            'items' => $items,
            'status' => $status,
        ]);
    }

    public function assistanceDone(AssistanceRequest $assistanceRequest): RedirectResponse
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

        return back()->with('ok', 'Permintaan ditandai selesai.');
    }

    public function complaintsIndex(Request $request): View
    {
        $status = $request->query('status');

        $items = ComplaintTicket::with('user')
            ->withCount('attachments')
            ->when(
                in_array($status, ['processing', 'done'], true),
                fn ($query) => $query->where('status', $status)
            )
            ->orderByDesc('id')
            ->limit(200)
            ->get();

        return view('admin.complaints', [
            'items' => $items,
            'status' => $status,
        ]);
    }

    public function complaintShow(ComplaintTicket $complaintTicket): View
    {
        $complaintTicket->load('user', 'attachments');

        return view('admin.complaint-show', [
            'ticket' => $complaintTicket,
        ]);
    }

    public function complaintDone(ComplaintTicket $complaintTicket): RedirectResponse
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

        return back()->with('ok', 'Tiket ditandai selesai.');
    }

    /**
     * Membuka atau mengunduh lampiran keluhan. File ada di penyimpanan
     * privat, jadi hanya bisa diakses lewat rute ini (butuh login petugas).
     */
    public function attachment(Request $request, ComplaintAttachment $attachment): Response
    {
        $disk = Storage::disk();

        abort_unless($disk->exists($attachment->path), 404, 'File tidak ditemukan.');

        if ($request->boolean('unduh')) {
            return $disk->download($attachment->path, $attachment->original_name);
        }

        return $disk->response($attachment->path, $attachment->original_name, [
            'Content-Type' => $attachment->mime ?: 'application/octet-stream',
            'X-Content-Type-Options' => 'nosniff',
        ]);
    }

    public function flightsIndex(): View
    {
        $bookings = Booking::with('user')
            ->orderByDesc('flight_date')
            ->orderByDesc('id')
            ->limit(100)
            ->get();

        return view('admin.flights', [
            'bookings' => $bookings,
        ]);
    }

    public function flightUpdate(Request $request, Booking $booking): RedirectResponse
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

        return back()->with('ok', "Penerbangan {$booking->flight_number} diperbarui.");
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