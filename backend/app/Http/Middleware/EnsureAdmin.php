<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureAdmin
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if (! $user || ! $user->is_admin) {
            // Aplikasi mendapat 403, browser diarahkan ke halaman masuk.
            if ($request->is('api/*')) {
                return response()->json(['message' => 'Khusus petugas.'], 403);
            }

            return redirect()->route('admin.login');
        }

        return $next($request);
    }
}