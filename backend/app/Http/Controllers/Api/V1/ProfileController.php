<?php

namespace App\Http\Controllers\Api\V1;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ProfileController extends ApiController
{
    public function show(Request $request): JsonResponse
    {
        $user = $request->user();
        if (!$user) {
            return $this->fail('Unauthenticated', 401);
        }

        $user->load('role');
        return $this->ok($user, 'Profil pengguna');
    }

    public function update(Request $request): JsonResponse
    {
        $user = $request->user();
        if (!$user) {
            return $this->fail('Unauthenticated', 401);
        }

        $validated = $request->validate([
            'name' => 'sometimes|string|max:255',
            'phone' => 'nullable|string|max:20',
            'nik' => 'nullable|string|size:16',
            'birth_date' => 'nullable|date',
            'gender' => 'nullable|in:laki_laki,perempuan',
            'blood_type' => 'nullable|in:A,B,AB,O',
            'allergies' => 'nullable|string',
        ]);

        $user->update($validated);
        $user->load('role');

        return $this->ok($user, 'Profil berhasil diperbarui');
    }
}
