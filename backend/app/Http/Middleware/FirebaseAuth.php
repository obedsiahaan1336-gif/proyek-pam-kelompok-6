<?php

namespace App\Http\Middleware;

use App\Exceptions\InvalidFirebaseTokenException;
use App\Models\User;
use App\Services\FirebaseTokenVerifier;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Symfony\Component\HttpFoundation\Response;

/**
 * Autentikasi F01: header "Authorization: Bearer <Firebase ID Token>" diverifikasi,
 * lalu firebase uid dipetakan ke baris users (beserta role-nya).
 */
class FirebaseAuth
{
    public function __construct(private FirebaseTokenVerifier $verifier)
    {
    }

    public function handle(Request $request, Closure $next): Response
    {
        $token = $request->bearerToken();
        if (! $token) {
            return $this->deny('Token autentikasi tidak ditemukan. Silakan masuk.', 401);
        }

        try {
            $claims = $this->verifier->verify($token);
        } catch (InvalidFirebaseTokenException $e) {
            return $this->deny($e->getMessage(), 401);
        }

        $user = User::with('role')->where('firebase_uid', $claims['sub'])->first();
        if (! $user) {
            return $this->deny('Akun belum terdaftar di sistem rumah sakit. Silakan masuk ulang.', 401);
        }
        if (! $user->is_active) {
            return $this->deny('Akun pengguna nonaktif. Hubungi admin.', 403);
        }

        Auth::setUser($user);
        $request->setUserResolver(fn () => $user);

        return $next($request);
    }

    private function deny(string $message, int $status): Response
    {
        return response()->json(['success' => false, 'message' => $message], $status);
    }
}