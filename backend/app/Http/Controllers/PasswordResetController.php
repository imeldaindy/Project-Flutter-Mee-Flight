<?php

namespace App\Http\Controllers;

use App\Models\User;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Illuminate\Validation\ValidationException;

class PasswordResetController extends Controller
{
    private const EXPIRE_MINUTES = 15;

    public function forgot(Request $request): JsonResponse
    {
        $request->merge([
            'email' => strtolower(trim((string) $request->input('email'))),
        ]);

        $data = $request->validate([
            'email' => ['required', 'email'],
        ], $this->messages(), $this->attributes());

        $user = User::where('email', $data['email'])->first();

        if ($user) {
            $code = (string) random_int(100000, 999999);

            DB::table('password_reset_tokens')->updateOrInsert(
                ['email' => $user->email],
                ['token' => Hash::make($code), 'created_at' => now()]
            );

            Mail::raw(
                "Kode reset kata sandi MeeFlight: {$code}\n\n"
                . 'Kode berlaku ' . self::EXPIRE_MINUTES . ' menit. '
                . 'Abaikan pesan ini kalau kamu tidak memintanya.',
                function ($message) use ($user) {
                    $message->to($user->email)
                        ->subject('Kode Reset Kata Sandi MeeFlight');
                }
            );
        }

        // Jawaban sama baik email terdaftar maupun tidak.
        return response()->json([
            'message' => 'Jika email terdaftar, kode reset sudah dikirim.',
        ]);
    }

    public function reset(Request $request): JsonResponse
    {
        $request->merge([
            'email' => strtolower(trim((string) $request->input('email'))),
        ]);

        $data = $request->validate([
            'email' => ['required', 'email'],
            'code' => ['required', 'digits:6'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ], $this->messages(), $this->attributes());

        $row = DB::table('password_reset_tokens')
            ->where('email', $data['email'])
            ->first();

        $user = User::where('email', $data['email'])->first();

        $valid = $row
            && $user
            && Carbon::parse($row->created_at)->gt(now()->subMinutes(self::EXPIRE_MINUTES))
            && Hash::check($data['code'], $row->token);

        if (! $valid) {
            throw ValidationException::withMessages([
                'code' => ['Kode salah atau sudah kedaluwarsa.'],
            ]);
        }

        $user->forceFill(['password' => $data['password']])->save();

        DB::table('password_reset_tokens')
            ->where('email', $user->email)
            ->delete();

        // Semua sesi login lama ikut keluar.
        $user->tokens()->delete();

        return response()->json([
            'message' => 'Kata sandi berhasil diubah.',
        ]);
    }

    private function messages(): array
    {
        return [
            'required' => ':attribute wajib diisi.',
            'email' => 'Format email tidak valid.',
            'digits' => 'Kode harus 6 digit angka.',
            'password.min' => 'Kata sandi minimal 8 karakter.',
            'password.confirmed' => 'Konfirmasi kata sandi tidak sama.',
        ];
    }

    private function attributes(): array
    {
        return [
            'email' => 'Email',
            'code' => 'Kode',
            'password' => 'Kata sandi',
        ];
    }
}