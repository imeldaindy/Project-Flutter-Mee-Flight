<?php

namespace App\Http\Controllers;

use App\Models\Booking;
use App\Models\Passenger;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class BookingController extends Controller
{
    /** Kursi yang selalu terisi (simulasi penumpang lain). */
    private const BASE_OCCUPIED = ['1E', '2D', '4B', '5A', '5F', '6E', '7D'];

    /** Pesawat simulasi per maskapai (dipilih konsisten dari nomor penerbangan). */
    private const FLEET = [
        'Garuda Indonesia' => ['Boeing 737-800', 'Airbus A330-300', 'Boeing 737 MAX 8'],
        'Lion Air' => ['Boeing 737-800', 'Boeing 737-900ER'],
        'Batik Air' => ['Airbus A320-200', 'Airbus A320neo', 'Boeing 737-800'],
        'Citilink' => ['Airbus A320-200', 'Airbus A320neo'],
    ];

    private const DEFAULT_FLEET = ['Airbus A320-200', 'Boeing 737-800'];

    public function index(Request $request): JsonResponse
    {
        $bookings = Booking::with('passengers')
            ->where('user_id', $request->user()->id)
            ->orderByDesc('id')
            ->get();

        // Penerbangan lama yang terminal/gate/pesawatnya masih kosong ikut diisi.
        foreach ($bookings as $booking) {
            $this->ensureFlightInfo($booking);
        }

        return response()->json([
            'bookings' => $bookings
                ->map(fn (Booking $booking) => $this->bookingData($booking))
                ->values(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $request->merge([
            'code' => strtoupper(trim((string) $request->input('code'))),
            'from_code' => strtoupper(trim((string) $request->input('from_code'))),
            'to_code' => strtoupper(trim((string) $request->input('to_code'))),
        ]);

        $data = $request->validate([
            'airline' => ['required', 'string', 'max:100'],
            'code' => [
                'required',
                'regex:/^[A-Z0-9]{5,8}$/',
                Rule::unique('bookings', 'code')->where(
                    fn ($query) => $query
                        ->where('user_id', $user->id)
                        ->where('airline', $request->input('airline'))
                ),
            ],
            'flight_number' => ['required', 'string', 'max:20'],
            'from_code' => ['required', 'string', 'size:3'],
            'from_name' => ['required', 'string', 'max:100'],
            'from_city' => ['required', 'string', 'max:100'],
            'to_code' => ['required', 'string', 'size:3', 'different:from_code'],
            'to_name' => ['required', 'string', 'max:100'],
            'to_city' => ['required', 'string', 'max:100'],
            'flight_date' => ['required', 'date_format:Y-m-d'],
            'depart_time' => ['required', 'date_format:H:i'],
            'arrive_time' => ['required', 'date_format:H:i'],
            'duration' => ['required', 'string', 'max:20'],
            'boarding_time' => ['required', 'date_format:H:i'],
            'passenger_name' => ['required', 'string', 'max:255'],
        ], $this->messages(), $this->attributes());

        $booking = $this->createBooking(
            $user,
            collect($data)->except('passenger_name')->all(),
            $data['passenger_name']
        );

        return response()->json([
            'booking' => $this->bookingData($booking->load('passengers')),
        ], 201);
    }

    public function addPassenger(Request $request, Booking $booking): JsonResponse
    {
        $this->authorizeBooking($request, $booking);

        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'category' => ['required', 'string', 'max:30'],
            'id_type' => ['required', 'string', 'max:20'],
            'id_number' => ['required', 'string', 'max:30'],
            'birth_date' => ['required', 'date_format:Y-m-d', 'before_or_equal:today'],
        ], $this->messages(), $this->attributes());

        $passenger = $booking->passengers()->create($data + ['is_primary' => false]);

        return response()->json([
            'passenger' => $this->passengerData($passenger),
        ], 201);
    }

    public function updatePassenger(Request $request, Passenger $passenger): JsonResponse
    {
        $this->authorizeBooking($request, $passenger->booking);

        $data = $request->validate([
            'id_type' => ['required', 'string', 'max:20'],
            'id_number' => ['required', 'string', 'max:30'],
            'birth_date' => ['required', 'date_format:Y-m-d', 'before_or_equal:today'],
        ], $this->messages(), $this->attributes());

        $passenger->update($data);

        return response()->json([
            'passenger' => $this->passengerData($passenger),
        ]);
    }

    /**
     * Kursi yang sudah terisi untuk penerbangan ini (tidak termasuk
     * kursi penumpang di pemesanan ini sendiri).
     */
    public function seats(Request $request, Booking $booking): JsonResponse
    {
        $this->authorizeBooking($request, $booking);

        return response()->json([
            'occupied_seats' => $this->occupiedSeats($booking),
        ]);
    }

    /**
     * Mengecek kursi pilihan tanpa menyimpan.
     */
    public function checkSeats(Request $request, Booking $booking): JsonResponse
    {
        $this->authorizeBooking($request, $booking);

        $this->validateSeating($request, $booking);

        return response()->json(['message' => 'Kursi tersedia.']);
    }

    /**
     * Menyimpan kursi, bagasi tambahan, dan status check-in penumpang.
     */
    public function checkIn(Request $request, Booking $booking): JsonResponse
    {
        $this->authorizeBooking($request, $booking);

        [$items, $passengers] = $this->validateSeating($request, $booking);

        DB::transaction(function () use ($items, $passengers) {
            foreach ($items as $item) {
                $passenger = $passengers[(int) $item['id']];

                $passenger->update([
                    'seat' => $item['seat'],
                    'extra_baggage_kg' => (int) ($item['extra_baggage_kg'] ?? 0),
                    'checked_in_at' => $passenger->checked_in_at ?? now(),
                ]);
            }
        });

        return response()->json([
            'booking' => $this->bookingData($booking->load('passengers')),
        ]);
    }

    private function authorizeBooking(Request $request, Booking $booking): void
    {
        abort_unless($booking->user_id === $request->user()->id, 404);
    }

    /**
     * Mengisi terminal, gate, grup boarding, dan pesawat yang masih kosong.
     * Ini simulasi (bukan data bandara): nilainya dihitung dari maskapai,
     * nomor penerbangan, dan tanggal, jadi penerbangan yang sama selalu
     * mendapat nilai yang sama.
     */
    private function ensureFlightInfo(Booking $booking): void
    {
        if (
            $booking->terminal
            && $booking->gate
            && $booking->boarding_group
            && $booking->aircraft
        ) {
            return;
        }

        $seed = crc32(implode('|', [
            $booking->airline,
            $booking->flight_number,
            $booking->flight_date->format('Y-m-d'),
        ]));

        $terminals = ['1', '2', '3'];
        $gateLetters = ['A', 'B', 'C', 'D'];
        $groups = ['A', 'B', 'C'];

        if (! $booking->terminal) {
            $booking->terminal = $terminals[$seed % 3];
        }

        if (! $booking->gate) {
            $booking->gate = $gateLetters[($seed >> 3) % 4] . (1 + (($seed >> 5) % 12));
        }

        if (! $booking->boarding_group) {
            $booking->boarding_group = $groups[($seed >> 9) % 3];
        }

        if (! $booking->aircraft) {
            $fleet = self::FLEET[$booking->airline] ?? self::DEFAULT_FLEET;
            $booking->aircraft = $fleet[($seed >> 11) % count($fleet)];
        }

        $booking->save();
    }

    /**
     * Daftar kursi terisi: kursi dasar ditambah kursi penumpang lain
     * di penerbangan yang sama (maskapai, nomor penerbangan, tanggal).
     */
    private function occupiedSeats(Booking $booking): array
    {
        $taken = Passenger::query()
            ->whereNotNull('seat')
            ->whereHas('booking', function ($query) use ($booking) {
                $query->where('airline', $booking->airline)
                    ->where('flight_number', $booking->flight_number)
                    ->whereDate('flight_date', $booking->flight_date->format('Y-m-d'))
                    ->where('id', '!=', $booking->id);
            })
            ->pluck('seat')
            ->all();

        return array_values(array_unique(array_merge(self::BASE_OCCUPIED, $taken)));
    }

    /**
     * Memvalidasi pilihan kursi. Mengembalikan [daftar item, penumpang by id].
     */
    private function validateSeating(Request $request, Booking $booking): array
    {
        $data = $request->validate([
            'passengers' => ['required', 'array', 'min:1'],
            'passengers.*.id' => ['required', 'integer'],
            'passengers.*.seat' => ['required', 'regex:/^[1-7][A-F]$/'],
            'passengers.*.extra_baggage_kg' => ['nullable', 'integer', 'in:0,5,10,15'],
        ], $this->messages(), $this->attributes());

        $items = collect($data['passengers']);

        $seats = $items->pluck('seat');

        if ($seats->unique()->count() !== $seats->count()) {
            throw ValidationException::withMessages([
                'passengers' => ['Dua penumpang tidak boleh memilih kursi yang sama.'],
            ]);
        }

        $ids = $items->pluck('id')->map(fn ($id) => (int) $id)->unique()->values()->all();

        $passengers = $booking->passengers()
            ->whereIn('id', $ids)
            ->get()
            ->keyBy('id');

        if ($passengers->count() !== count($ids)) {
            throw ValidationException::withMessages([
                'passengers' => ['Penumpang tidak ditemukan pada pemesanan ini.'],
            ]);
        }

        $occupied = $this->occupiedSeats($booking);

        foreach ($items as $item) {
            if (in_array($item['seat'], $occupied, true)) {
                throw ValidationException::withMessages([
                    'passengers' => ["Kursi {$item['seat']} sudah terisi. Pilih kursi lain."],
                ]);
            }
        }

        return [$items, $passengers];
    }

    private function createBooking(User $user, array $attributes, string $passengerName): Booking
    {
        $booking = Booking::create($attributes + ['user_id' => $user->id]);

        $this->ensureFlightInfo($booking);

        // Kalau penumpang utama adalah pemilik akun, pakai data identitas akunnya.
        $ownerName = (string) ($user->id_name ?: $user->name);
        $isOwner = mb_strtolower(trim($passengerName)) === mb_strtolower(trim($ownerName));

        $booking->passengers()->create([
            'name' => trim($passengerName),
            'category' => 'Dewasa',
            'is_primary' => true,
            'id_type' => 'KTP',
            'id_number' => $isOwner ? $user->id_number : null,
            'birth_date' => ($isOwner && $user->birth_date)
                ? Carbon::parse($user->birth_date)->format('Y-m-d')
                : null,
        ]);

        return $booking;
    }

    private function bookingData(Booking $booking): array
    {
        return [
            'id' => $booking->id,
            'code' => $booking->code,
            'airline' => $booking->airline,
            'flight_number' => $booking->flight_number,
            'aircraft' => $booking->aircraft,
            'from_code' => $booking->from_code,
            'from_name' => $booking->from_name,
            'from_city' => $booking->from_city,
            'to_code' => $booking->to_code,
            'to_name' => $booking->to_name,
            'to_city' => $booking->to_city,
            'flight_date' => $booking->flight_date->format('Y-m-d'),
            'depart_time' => $booking->depart_time,
            'arrive_time' => $booking->arrive_time,
            'duration' => $booking->duration,
            'boarding_time' => $booking->boarding_time,
            'terminal' => $booking->terminal,
            'gate' => $booking->gate,
            'boarding_group' => $booking->boarding_group,
            'travel_class' => $booking->travel_class,
            'baggage_kg' => $booking->baggage_kg,
            'occupied_seats' => $this->occupiedSeats($booking),
            'passengers' => $booking->passengers
                ->map(fn (Passenger $passenger) => $this->passengerData($passenger))
                ->values(),
        ];
    }

    private function passengerData(Passenger $passenger): array
    {
        return [
            'id' => $passenger->id,
            'name' => $passenger->name,
            'category' => $passenger->category,
            'is_primary' => $passenger->is_primary,
            'id_type' => $passenger->id_type,
            'id_number' => $passenger->id_number,
            'birth_date' => $passenger->birth_date?->format('Y-m-d'),
            'seat' => $passenger->seat,
            'extra_baggage_kg' => (int) $passenger->extra_baggage_kg,
            'checked_in' => $passenger->checked_in_at !== null,
        ];
    }

    private function messages(): array
    {
        return [
            'required' => ':attribute wajib diisi.',
            'string' => ':attribute tidak valid.',
            'max' => ':attribute terlalu panjang.',
            'size' => ':attribute tidak valid.',
            'integer' => ':attribute tidak valid.',
            'array' => ':attribute tidak valid.',
            'in' => ':attribute tidak valid.',
            'date_format' => 'Format :attribute tidak valid.',
            'code.regex' => 'Kode booking terdiri dari 5 sampai 8 huruf atau angka.',
            'code.unique' => 'Kode booking ini sudah terdaftar untuk maskapai tersebut.',
            'to_code.different' => 'Bandara asal dan tujuan tidak boleh sama.',
            'birth_date.before_or_equal' => 'Tanggal lahir tidak boleh di masa depan.',
            'passengers.min' => 'Pilih minimal satu penumpang.',
            'passengers.*.seat.required' => 'Kursi wajib dipilih.',
            'passengers.*.seat.regex' => 'Kursi tidak valid.',
            'passengers.*.extra_baggage_kg.in' => 'Jumlah bagasi tambahan tidak valid.',
        ];
    }

    private function attributes(): array
    {
        return [
            'airline' => 'Maskapai',
            'code' => 'Kode booking',
            'flight_number' => 'Nomor penerbangan',
            'from_code' => 'Bandara asal',
            'from_name' => 'Nama bandara asal',
            'from_city' => 'Kota asal',
            'to_code' => 'Bandara tujuan',
            'to_name' => 'Nama bandara tujuan',
            'to_city' => 'Kota tujuan',
            'flight_date' => 'Tanggal berangkat',
            'depart_time' => 'Jam berangkat',
            'arrive_time' => 'Jam tiba',
            'duration' => 'Durasi',
            'boarding_time' => 'Jam boarding',
            'passenger_name' => 'Nama penumpang',
            'name' => 'Nama',
            'category' => 'Kategori',
            'id_type' => 'Jenis identitas',
            'id_number' => 'Nomor identitas',
            'birth_date' => 'Tanggal lahir',
            'passengers' => 'Data penumpang',
            'passengers.*.id' => 'Penumpang',
            'passengers.*.seat' => 'Kursi',
            'passengers.*.extra_baggage_kg' => 'Bagasi tambahan',
        ];
    }
}