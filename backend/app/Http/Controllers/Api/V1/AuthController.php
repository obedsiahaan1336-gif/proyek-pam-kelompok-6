<?php

namespace App\Http\Controllers\Api\V1;

use App\Exceptions\InvalidFirebaseTokenException;
use App\Models\Role;
use App\Models\User;
use App\Services\FirebaseTokenVerifier;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * F01 Registrasi & Login.
 *
 * Klien login ke Firebase Authentication (email/password atau Google Sign-In),
 * lalu mengirim Firebase ID Token ke POST /auth/firebase. Server memverifikasi
 * token, memetakan ke data user + role di database, dan membuat akun Pasien
 * baru bila belum ada. Server TIDAK pernah memercayai email/id kiriman klien.
 */
class AuthController extends ApiController
{
    public function firebase(Request $request, FirebaseTokenVerifier $verifier): JsonResponse
    {
        $input = $request->validate([
            'name' => 'nullable|string|max:100',
            'phone' => 'nullable|string|max:20',
        ]);

        $token = $request->bearerToken();
        if (! $token) {
            return $this->fail('Token Firebase tidak ditemukan.', 401);
        }

        try {
            $claims = $verifier->verify($token);
        } catch (InvalidFirebaseTokenException $e) {
            return $this->fail($e->getMessage(), 401);
        }

        $uid = $claims['sub'];
        $email = strtolower((string) ($claims['email'] ?? ''));
        if ($email === '') {
            return $this->fail('Akun Firebase tidak memiliki alamat email.', 422);
        }
        $emailVerified = (bool) ($claims['email_verified'] ?? false);

        $user = User::with('role')->where('firebase_uid', $uid)->first();

        if (! $user) {
            $existing = User::with('role')->where('email', $email)->first();

            if ($existing) {
                // Akun seeder (admin/dokter/pasien demo) masih ber-uid placeholder "dummy-*".
                $isPlaceholder = $existing->firebase_uid === null
                    || str_starts_with($existing->firebase_uid, 'dummy-');

                if (! $isPlaceholder) {
                    return $this->fail('Email ini sudah terhubung ke akun Firebase lain.', 409);
                }
                if (! $emailVerified && ! config('firebase.link_unverified_email')) {
                    return $this->fail('Email belum terverifikasi. Verifikasi email atau masuk dengan Google.', 403);
                }

                $existing->update(['firebase_uid' => $uid]);
                $user = $existing;
            } else {
                $pasien = Role::where('code', 'pasien')->firstOrFail();
                $user = User::create([
                    'role_id' => $pasien->id,
                    'firebase_uid' => $uid,
                    'name' => $input['name'] ?? $claims['name'] ?? explode('@', $email)[0],
                    'email' => $email,
                    'phone' => $input['phone'] ?? null,
                    'photo_url' => $claims['picture'] ?? null,
                    'is_active' => true,
                ]);
                $user->load('role');
            }
        }

        if (! $user->is_active) {
            return $this->fail('Akun pengguna nonaktif. Hubungi admin.', 403);
        }

        return $this->ok($this->payload($user), 'Login berhasil');
    }

    public function me(Request $request): JsonResponse
    {
        $user = $request->user();
        $user->load(['role', 'doctor.specialization']);

        return $this->ok($this->payload($user) + ['doctor' => $user->doctor], 'Profil pengguna');
    }

    /** @return array<string,mixed> */
    private function payload(User $user): array
    {
        return [
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
            'phone' => $user->phone,
            'role' => $user->role?->code ?? 'pasien',
            'role_name' => $user->role?->name ?? 'Pasien',
            'user' => $user,
        ];
    }
}