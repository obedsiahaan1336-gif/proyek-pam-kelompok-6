<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Doctor;
use App\Models\Role;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AdminDoctorController extends ApiController
{
    public function index(): JsonResponse
    {
        $doctors = Doctor::with(['user', 'specialization'])
            ->orderBy('id', 'desc')
            ->get();

        return $this->ok($doctors, 'Daftar dokter');
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|max:255|unique:users,email',
            'phone' => 'nullable|string|max:20',
            'specialization_id' => 'required|exists:specializations,id',
            'license_number' => 'required|string|max:255|unique:doctors,license_number',
            'consultation_fee' => 'required|numeric|min:0',
            'bio' => 'nullable|string',
        ]);

        return DB::transaction(function () use ($validated) {
            $dokterRole = Role::where('code', 'dokter')->first();

            $user = User::create([
                'role_id' => $dokterRole ? $dokterRole->id : 2,
                'firebase_uid' => 'dev-doc-uid-' . time(),
                'name' => $validated['name'],
                'email' => $validated['email'],
                'phone' => $validated['phone'] ?? null,
                'is_active' => true,
            ]);

            $doctor = Doctor::create([
                'user_id' => $user->id,
                'specialization_id' => $validated['specialization_id'],
                'license_number' => $validated['license_number'],
                'consultation_fee' => $validated['consultation_fee'],
                'bio' => $validated['bio'] ?? null,
                'is_active' => true,
            ]);

            $doctor->load(['user', 'specialization']);

            return $this->ok($doctor, 'Dokter berhasil ditambahkan', 201);
        });
    }

    public function update(Request $request, int $id): JsonResponse
    {
        $doctor = Doctor::with('user')->find($id);
        if (!$doctor) {
            return $this->fail('Dokter tidak ditemukan', 404);
        }

        $validated = $request->validate([
            'name' => 'sometimes|string|max:255',
            'phone' => 'nullable|string|max:20',
            'specialization_id' => 'sometimes|exists:specializations,id',
            'license_number' => 'sometimes|string|max:255|unique:doctors,license_number,' . $id,
            'consultation_fee' => 'sometimes|numeric|min:0',
            'bio' => 'nullable|string',
            'is_active' => 'sometimes|boolean',
        ]);

        DB::transaction(function () use ($doctor, $validated) {
            if (isset($validated['name']) || isset($validated['phone']) || isset($validated['is_active'])) {
                $userUpdates = [];
                if (isset($validated['name'])) $userUpdates['name'] = $validated['name'];
                if (isset($validated['phone'])) $userUpdates['phone'] = $validated['phone'];
                if (isset($validated['is_active'])) $userUpdates['is_active'] = $validated['is_active'];

                $doctor->user->update($userUpdates);
            }

            $doctorUpdates = array_intersect_key($validated, array_flip([
                'specialization_id', 'license_number', 'consultation_fee', 'bio', 'is_active'
            ]));

            if (!empty($doctorUpdates)) {
                $doctor->update($doctorUpdates);
            }
        });

        $doctor->load(['user', 'specialization']);
        return $this->ok($doctor, 'Data dokter berhasil diperbarui');
    }

    public function destroy(int $id): JsonResponse
    {
        $doctor = Doctor::find($id);
        if (!$doctor) {
            return $this->fail('Dokter tidak ditemukan', 404);
        }

        $doctor->update(['is_active' => false]);
        if ($doctor->user) {
            $doctor->user->update(['is_active' => false]);
        }

        return $this->ok($doctor, 'Dokter dinonaktifkan');
    }
}
