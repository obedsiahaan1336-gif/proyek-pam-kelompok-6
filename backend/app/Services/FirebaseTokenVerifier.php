<?php

namespace App\Services;

use App\Exceptions\InvalidFirebaseTokenException;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;

/**
 * Memverifikasi Firebase ID Token (F01) tanpa service account:
 * tanda tangan RS256 dicek dengan sertifikat publik Google, lalu klaim
 * aud/iss/sub/exp diperiksa sesuai dokumentasi Firebase.
 * Token dari login email/password maupun Google Sign-In (lewat Firebase Auth)
 * sama-sama berupa Firebase ID Token.
 */
class FirebaseTokenVerifier
{
    private const CERTS_URL = 'https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com';

    /** @var callable|null fungsi () => array<string,string> kid => sertifikat PEM */
    private $certsProvider;

    public function __construct(private ?string $projectId = null, ?callable $certsProvider = null)
    {
        $this->projectId = $projectId ?? config('firebase.project_id');
        $this->certsProvider = $certsProvider;
    }

    /**
     * @return array<string,mixed> klaim token (sub = firebase uid, email, dst.)
     */
    public function verify(string $idToken): array
    {
        if (! $this->projectId) {
            throw new InvalidFirebaseTokenException('FIREBASE_PROJECT_ID belum diatur di .env server.');
        }

        $keys = [];
        foreach ($this->certificates() as $kid => $cert) {
            $keys[$kid] = new Key($cert, 'RS256');
        }

        try {
            JWT::$leeway = 60;
            $claims = (array) JWT::decode($idToken, $keys);
        } catch (\Throwable $e) {
            throw new InvalidFirebaseTokenException('Token Firebase tidak valid atau kedaluwarsa.', 0, $e);
        }

        if (($claims['aud'] ?? null) !== $this->projectId) {
            throw new InvalidFirebaseTokenException('Token bukan untuk project Firebase ini.');
        }
        if (($claims['iss'] ?? null) !== 'https://securetoken.google.com/'.$this->projectId) {
            throw new InvalidFirebaseTokenException('Penerbit token tidak sesuai.');
        }
        if (! is_string($claims['sub'] ?? null) || $claims['sub'] === '') {
            throw new InvalidFirebaseTokenException('Token tidak memuat identitas pengguna.');
        }
        if (isset($claims['auth_time']) && $claims['auth_time'] > time() + 60) {
            throw new InvalidFirebaseTokenException('Waktu autentikasi token tidak valid.');
        }

        return $claims;
    }

    /** @return array<string,string> */
    private function certificates(): array
    {
        if ($this->certsProvider) {
            return ($this->certsProvider)();
        }

        $certs = Cache::get('firebase.certs');
        if (is_array($certs) && $certs) {
            return $certs;
        }

        $response = Http::timeout(10)->get(self::CERTS_URL);
        if (! $response->ok() || ! is_array($response->json())) {
            throw new InvalidFirebaseTokenException('Gagal mengambil sertifikat verifikasi Firebase.');
        }

        $certs = $response->json();
        $maxAge = 3600;
        if (preg_match('/max-age=(\d+)/', (string) $response->header('Cache-Control'), $m)) {
            $maxAge = max(60, (int) $m[1]);
        }
        Cache::put('firebase.certs', $certs, $maxAge);

        return $certs;
    }
}