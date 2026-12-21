<?php

namespace App\Http\Middleware;

use App\Models\User;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Symfony\Component\HttpFoundation\Response;

class DevAuth
{
    public function handle(Request $request, Closure $next): Response
    {
        if (!config('dev.auth_enabled')) {
            return response()->json([
                'success' => false,
                'message' => 'Autentikasi belum tersedia: Firebase Auth belum dikonfigurasi dan dev auth nonaktif.',
            ], 401);
        }

        $userId = $request->header('X-Dev-User-Id');
        $userEmail = $request->header('X-Dev-User-Email');

        $user = null;

        if ($userEmail) {
            $user = User::with('role')->where('email', $userEmail)->first();
        } else if ($userId) {
            $user = User::with('role')->find($userId);
        }

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Akun email tidak terdaftar di sistem rumah sakit. Silakan lakukan registrasi terlebih dahulu.',
            ], 401);
        }

        if (!$user->is_active) {
            return response()->json([
                'success' => false,
                'message' => 'Pengguna nonaktif.',
            ], 403);
        }

        Auth::setUser($user);
        $request->setUserResolver(fn () => $user);

        return $next($request);
    }
}
