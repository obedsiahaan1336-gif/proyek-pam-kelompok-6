<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Specialization;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AdminSpecializationController extends ApiController
{
    public function index(): JsonResponse
    {
        $specializations = Specialization::orderBy('id', 'asc')->get();
        return $this->ok($specializations, 'Daftar spesialisasi');
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255|unique:specializations,name',
            'description' => 'nullable|string',
            'is_active' => 'sometimes|boolean',
        ]);

        $spec = Specialization::create([
            'name' => $validated['name'],
            'description' => $validated['description'] ?? null,
            'is_active' => $validated['is_active'] ?? true,
        ]);

        return $this->ok($spec, 'Spesialisasi berhasil ditambahkan', 201);
    }

    public function update(Request $request, int $id): JsonResponse
    {
        $spec = Specialization::find($id);
        if (!$spec) {
            return $this->fail('Spesialisasi tidak ditemukan', 404);
        }

        $validated = $request->validate([
            'name' => 'sometimes|string|max:255|unique:specializations,name,' . $id,
            'description' => 'nullable|string',
            'is_active' => 'sometimes|boolean',
        ]);

        $spec->update($validated);

        return $this->ok($spec, 'Spesialisasi berhasil diperbarui');
    }

    public function destroy(int $id): JsonResponse
    {
        $spec = Specialization::find($id);
        if (!$spec) {
            return $this->fail('Spesialisasi tidak ditemukan', 404);
        }

        $spec->update(['is_active' => false]);

        return $this->ok($spec, 'Spesialisasi dinonaktifkan');
    }
}
