<?php

namespace App\Http\Controllers;

use App\Models\Booking;
use App\Models\Payment;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class PaymentController extends Controller
{
    // Harus sama dengan baggagePricePerKg dan baggageServiceFee di lib/core/pricing.dart.
    private const PRICE_PER_KG = 50000;
    private const SERVICE_FEE = 5000;

    public function index(Request $request): JsonResponse
    {
        $payments = Payment::where('user_id', $request->user()->id)
            ->orderByDesc('id')
            ->get();

        return response()->json([
            'payments' => $payments
                ->map(fn (Payment $payment) => $this->paymentData($payment))
                ->values(),
        ]);
    }

    /**
     * Pembayaran simulasi: server menghitung nominal dan membuat ID transaksi.
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $data = $request->validate([
            'booking_id' => ['required', 'integer'],
            'method' => ['required', Rule::in(['QRIS'])],
            'extra_kg' => ['required', 'integer', 'min:5', 'max:200', 'multiple_of:5'],
            'passenger_ids' => ['required', 'array', 'min:1'],
            'passenger_ids.*' => ['integer'],
        ], $this->messages(), $this->attributes());

        $booking = Booking::with('passengers')
            ->where('user_id', $user->id)
            ->find($data['booking_id']);

        if (! $booking) {
            throw ValidationException::withMessages([
                'booking_id' => ['Pemesanan tidak ditemukan.'],
            ]);
        }

        $ids = array_values(array_unique($data['passenger_ids']));
        $passengers = $booking->passengers->whereIn('id', $ids);

        if ($passengers->count() !== count($ids)) {
            throw ValidationException::withMessages([
                'passenger_ids' => ['Data penumpang tidak sesuai dengan pemesanan.'],
            ]);
        }

        $baggageAmount = $data['extra_kg'] * self::PRICE_PER_KG;

        $payment = Payment::create([
            'user_id' => $user->id,
            'booking_id' => $booking->id,
            'transaction_id' => $this->newTransactionId(),
            'method' => $data['method'],
            'status' => 'paid',
            'extra_kg' => $data['extra_kg'],
            'baggage_amount' => $baggageAmount,
            'service_fee' => self::SERVICE_FEE,
            'total' => $baggageAmount + self::SERVICE_FEE,
            'passenger_names' => $passengers->pluck('name')->values()->all(),
            'flight_label' => "{$booking->flight_number} · {$booking->from_code}-{$booking->to_code}",
            'booking_code' => $booking->code,
            'flight_date' => $booking->flight_date,
            'paid_at' => now(),
        ]);

        return response()->json([
            'payment' => $this->paymentData($payment),
        ], 201);
    }

    private function newTransactionId(): string
    {
        do {
            $id = 'TRX-' . str_pad((string) random_int(0, 9999999), 7, '0', STR_PAD_LEFT);
        } while (Payment::where('transaction_id', $id)->exists());

        return $id;
    }

    private function paymentData(Payment $payment): array
    {
        return [
            'id' => $payment->id,
            'transaction_id' => $payment->transaction_id,
            'method' => $payment->method,
            'status' => $payment->status,
            'extra_kg' => $payment->extra_kg,
            'baggage_amount' => $payment->baggage_amount,
            'service_fee' => $payment->service_fee,
            'total' => $payment->total,
            'passenger_names' => $payment->passenger_names,
            'flight_label' => $payment->flight_label,
            'booking_code' => $payment->booking_code,
            'flight_date' => $payment->flight_date->format('Y-m-d'),
            // Dikirim dengan zona waktu WIB (+07:00).
            'paid_at' => $payment->paid_at
                ->copy()
                ->timezone('Asia/Jakarta')
                ->toIso8601String(),
        ];
    }

    private function messages(): array
    {
        return [
            'required' => ':attribute wajib diisi.',
            'integer' => ':attribute tidak valid.',
            'array' => ':attribute tidak valid.',
            'in' => 'Metode pembayaran tidak didukung.',
            'extra_kg.min' => 'Tambahan bagasi minimal 5 kg.',
            'extra_kg.max' => 'Tambahan bagasi terlalu besar.',
            'extra_kg.multiple_of' => 'Tambahan bagasi harus kelipatan 5 kg.',
            'passenger_ids.min' => 'Pilih minimal satu penumpang.',
        ];
    }

    private function attributes(): array
    {
        return [
            'booking_id' => 'Pemesanan',
            'method' => 'Metode pembayaran',
            'extra_kg' => 'Tambahan bagasi',
            'passenger_ids' => 'Penumpang',
        ];
    }
}