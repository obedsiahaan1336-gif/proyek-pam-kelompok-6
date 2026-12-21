<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Role;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AuthController extends ApiController
{
    public function register(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|max:255|unique:users,email',
            'phone' => 'nullable|string|max:20',
            'firebase_uid' => 'nullable|string|max:255',
        ], [
            'email.required' => 'Email wajib diisi.',
            'email.email' => 'Format alamat email tidak valid.',
            'email.unique' => 'Alamat email ini sudah terdaftar di sistem. Silakan masuk.',
        ]);

        $pasienRole = Role::where('code', 'pasien')->first();

        $user = User::create([
            'role_id' => $pasienRole ? $pasienRole->id : 3,
            'firebase_uid' => $validated['firebase_uid'] ?? 'google-uid-' . time(),
            'name' => $validated['name'],
            'email' => strtolower($validated['email']),
            'phone' => $validated['phone'] ?? null,
            'is_active' => true,
        ]);

        $user->load('role');

        return $this->ok($user, 'Registrasi akun berhasil. Silakan masuk.', 201);
    }

    public function login(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => 'required|email',
        ], [
            'email.required' => 'Alamat email wajib diisi.',
            'email.email' => 'Format alamat email tidak valid.',
        ]);

        $email = strtolower($validated['email']);
        $user = User::where('email', $email)->with('role')->first();

        if (!$user) {
            return $this->fail("Akun dengan email '{$email}' tidak ditemukan di database rumah sakit. Silakan daftar terlebih dahulu.", 404);
        }

        if (!$user->is_active) {
            return $this->fail('Akun pengguna nonaktif. Silakan hubungi admin.', 403);
        }

        return $this->ok([
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
            'phone' => $user->phone,
            'role' => $user->role ? $user->role->code : 'pasien',
            'role_name' => $user->role ? $user->role->name : 'Pasien',
            'user' => $user,
        ], 'Login berhasil');
    }

    public function googleLogin(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => 'required|email',
            'name' => 'nullable|string|max:255',
            'google_id' => 'nullable|string',
        ], [
            'email.required' => 'Email dari akun Google wajib ada.',
            'email.email' => 'Format email Google tidak valid.',
        ]);

        $email = strtolower($validated['email']);
        $user = User::where('email', $email)->with('role')->first();

        if (!$user) {
            // Auto registrasi akun Google Pasien jika belum ada
            $pasienRole = Role::where('code', 'pasien')->first();
            $user = User::create([
                'role_id' => $pasienRole ? $pasienRole->id : 3,
                'firebase_uid' => $validated['google_id'] ?? 'google-auth-' . time(),
                'name' => $validated['name'] ?? explode('@', $email)[0],
                'email' => $email,
                'is_active' => true,
            ]);
            $user->load('role');
        }

        if (!$user->is_active) {
            return $this->fail('Akun pengguna nonaktif.', 403);
        }

        return $this->ok([
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
            'phone' => $user->phone,
            'role' => $user->role ? $user->role->code : 'pasien',
            'role_name' => $user->role ? $user->role->name : 'Pasien',
            'user' => $user,
        ], 'Login Google berhasil');
    }

    public function me(Request $request): JsonResponse
    {
        $user = $request->user();

        if (!$user) {
            return $this->fail('Unauthenticated', 401);
        }

        $user->load(['role', 'doctor.specialization']);

        return $this->ok($user, 'Profil pengguna');
    }
}
